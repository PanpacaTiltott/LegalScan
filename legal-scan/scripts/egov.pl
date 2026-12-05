#!/usr/bin/env perl
# e-Gov 法令 API v2 から、現行の条文と改正の予定を取る。
#
#   perl egov.pl find <法令名の一部>            法令 ID と、現行版の施行日を探す
#   perl egov.pl rev  <法令ID>                  改正の履歴と、未施行の改正を見る
#   perl egov.pl art  <法令ID> <条> [<条> ...]  条文を読む（第2条の2 は 2_2、第29条2項だけは 29:2、1項と4項は 3:1,4）
#                                               <法令ID> に rev の行末の版 ID を入れると、未施行の版を読める
#   perl egov.pl grep <法令ID> <語> [<語> ...]  語を含む条を探す（全部の語を含む条）
#
# 例: perl egov.pl art 327AC0000000165 17
use strict;
use warnings;
use utf8;
use JSON::PP;
use Encode qw(decode encode);

binmode(STDOUT, ":raw"); binmode(STDERR, ":utf8");
my $API = 'https://laws.e-gov.go.jp/api/2';

sub out { print encode('UTF-8', join('', @_)); }

sub enc {
    my ($s) = @_;
    my $b = encode('UTF-8', $s);
    $b =~ s/([^A-Za-z0-9_.~-])/sprintf('%%%02X', ord($1))/ge;
    return $b;
}

sub get {
    my ($url) = @_;
    my $body = `curl -s -m 60 --retry 2 "$url"`;
    die "e-Gov から取れませんでした: $url\n" if $? != 0 || $body eq '';
    my $j = eval { JSON::PP->new->utf8->decode($body) };
    die "e-Gov の応答を読めませんでした: $url\n" . substr($body, 0, 300) . "\n" if !$j;
    die "e-Gov のエラー: " . encode('UTF-8', $j->{message} // '') . " ($url)\n"
        if ref($j) eq 'HASH' && exists $j->{code} && !exists $j->{law_info} && !exists $j->{laws};
    return $j;
}

# 条文の木を、読める文にする
sub text {
    my ($n) = @_;
    return $n unless ref $n;
    my $tag = $n->{tag} // '';
    return '' if $tag eq 'Rt';                       # ルビは捨てる
    my $s = join('', map { text($_) } @{ $n->{children} // [] });
    return "$s\n" if $tag =~ /^(ArticleCaption|ParagraphSentence|ItemSentence|Subitem\dSentence|TableRow|SupplProvisionLabel)$/;
    return "$s " if $tag =~ /^(ArticleTitle|ParagraphNum|ItemTitle|Subitem\dTitle|Column|TableColumn)$/;
    return $s;
}

sub header {
    my ($j) = @_;
    my $r = $j->{revision_info} // {};
    my $st = ($r->{current_revision_status} // '') eq 'UnEnforced' ? '未施行の版' : '現行の版';
    out(sprintf("# %s（%s）\n# %s　施行日 %s　改正法 %s\n# https://laws.e-gov.go.jp/law/%s\n\n",
        $r->{law_title} // '', $j->{law_info}{law_num} // '', $st,
        $r->{amendment_enforcement_date} // $r->{amendment_scheduled_enforcement_date} // '未定',
        $r->{amendment_law_num} // 'なし',
        $j->{law_info}{law_id} // ''));
}

sub walk {
    my ($n, $cb, $suppl) = @_;
    return unless ref $n eq 'HASH';
    $suppl = 1 if ($n->{tag} // '') eq 'SupplProvision';
    $cb->($n, $suppl) if ($n->{tag} // '') eq 'Article';
    walk($_, $cb, $suppl) for @{ $n->{children} // [] };
}

my $cmd = shift @ARGV // '';
my @args = map { decode('UTF-8', $_) } @ARGV;
if ($cmd =~ /^(rev|art|grep)$/ && @args) {           # シェルに渡すので、形を確かめる
    die "法令 ID の形が違います: $args[0]\n" unless $args[0] =~ /^[0-9A-Za-z_]+$/;
    if ($cmd eq 'art') { for (@args[1..$#args]) { die "条の形が違います: $_\n" unless /^[0-9_]+(:[0-9,]+)?$/; } }
}

if ($cmd eq 'find' && @args) {
    my $j = get("$API/laws?law_title=" . enc($args[0]) . "&limit=20");
    for my $l (@{ $j->{laws} // [] }) {
        my $r = $l->{current_revision_info} // $l->{revision_info} // {};
        out(sprintf("%s\t%s\t施行 %s\t%s\n", $l->{law_info}{law_id}, $r->{law_title} // '',
            $r->{amendment_enforcement_date} // '不明',
            ($r->{repeal_status} // 'None') eq 'None' ? '' : '廃止・失効: ' . $r->{repeal_status}));
    }
    out("見つかりませんでした。名前を短くして探してください。\n") unless @{ $j->{laws} // [] };
}
elsif ($cmd eq 'rev' && @args) {
    my $j = get("$API/law_revisions/$args[0]");
    my $n = 0;
    for my $r (@{ $j->{revisions} // [] }) {
        last if ++$n > 12;
        my $st = $r->{current_revision_status} // '';
        my $mark = $st eq 'UnEnforced' ? '未施行' : $st eq 'CurrentEnforced' ? '現行' : '過去';
        out(sprintf("%s\t施行 %s\t公布 %s\t%s %s\t%s\t%s\n", $mark,
            $r->{amendment_enforcement_date} // '未定', $r->{amendment_promulgate_date} // '',
            $r->{amendment_law_num} // '', $r->{amendment_law_title} // '',
            $r->{amendment_enforcement_comment} // '', $r->{law_revision_id} // ''));
    }
    out("\n未施行の版の条文は、art の <法令ID> の所に行末の版 ID を入れると読める。\n");
}
elsif ($cmd eq 'art' && @args >= 2) {
    my $id = shift @args;
    my $first = 1;
    my $failed = 0;
    for my $spec (@args) {
        my ($a, $paras) = split /:/, $spec, 2;       # 29:2 や 3:1,4 で項を選ぶ
        my $j = eval { get("$API/law_data/$id?elm=MainProvision-Article_$a&response_format=json") };
        if (!$j || !$j->{law_full_text}) {
            out("第${a}条は取れませんでした（条番号を確かめる。枝番は 2_2 の形）。\n\n");
            $failed = 1;
            next;
        }
        header($j) if $first; $first = 0;
        my $art = $j->{law_full_text};
        if (defined $paras) {
            my %want = map { $_ => 1 } split /,/, $paras;
            $art = { %$art, children => [ grep {
                !ref($_) || ($_->{tag} // '') ne 'Paragraph' || $want{ $_->{attr}{Num} // '' }
            } @{ $art->{children} // [] } ] };
        }
        out(text($art), "\n");
    }
    exit 1 if $failed;
}
elsif ($cmd eq 'grep' && @args >= 2) {
    my $id = shift @args;
    my $j = get("$API/law_data/$id?response_format=json");
    header($j);
    my $hits = 0;
    walk($j->{law_full_text}, sub {
        my ($art, $suppl) = @_;
        return if $suppl;                            # 附則（経過措置）は探さない
        my $t = text($art);
        for my $w (@args) { return if index($t, $w) < 0; }
        $hits++;
        if ($hits <= 15) {
            $t = substr($t, 0, 1200) . "…（続きは art で読む）\n" if length($t) > 1200;
            out("[第" . ($art->{attr}{Num} // '?') . "条] ", $t, "\n");
        }
    });
    out("当たった条: $hits（表示は 15 まで）\n");
}
else {
    out("使い方:\n  perl egov.pl find <法令名の一部>\n  perl egov.pl rev  <法令ID>\n  perl egov.pl art  <法令ID> <条> [<条> ...]\n  perl egov.pl grep <法令ID> <語> [<語> ...]\n");
    exit 1;
}
