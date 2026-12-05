use strict;
use warnings;
use utf8;
use Test::More;
BEGIN { $0 =~ s{\\}{/}g; }
use FindBin;
use Encode qw(encode decode);

require "$FindBin::Bin/../legal-scan/scripts/egov.pl";

sub article {
    my ($num) = @_;
    return { tag => 'Article', attr => { Num => $num }, children => [
        { tag => 'ArticleTitle', children => ["ARTICLE $num"] },
        map { +{ tag => 'Paragraph', attr => { Num => "$_" }, children => [
            { tag => 'ParagraphSentence', children => ["BODY $_"] }
        ] } } (1, 2)
    ] };
}

sub response {
    my ($num, $status) = @_;
    return { law_info => { law_id => 'TEST', law_num => 'TEST LAW' },
        revision_info => { law_title => 'Test', current_revision_status => $status,
            law_revision_id => "TEST_REV_$status", amendment_enforcement_date => '2000-01-01' },
        law_full_text => article($num) };
}

sub run_case {
    my ($getter, @args) = @_;
    my ($stdout, $stderr) = ('', '');
    my ($code, $error);
    {
        no warnings qw(redefine once);
        local *main::get = $getter;
        local *STDOUT;
        local *STDERR;
        open STDOUT, '>:raw', \$stdout or die $!;
        open STDERR, '>:encoding(UTF-8)', \$stderr or die $!;
        $code = eval { main::main(map { encode('UTF-8', $_) } @args) };
        $error = $@;
    }
    return ($code, decode('UTF-8', $stdout), decode('UTF-8', $stderr), $error);
}

my $normal = sub {
    my ($url) = @_;
    my ($num) = $url =~ /Article_([0-9_]+)/;
    return response($num // '2', 'CurrentEnforced');
};

subtest 'article and paragraph selection' => sub {
    my ($code, $out, $err) = run_case($normal, 'art', 'TEST', '2:1');
    is($code, 0, 'success');
    like($out, qr/BODY 1/, 'requested paragraph');
    unlike($out, qr/BODY 2/, 'other paragraph omitted');
    is($err, '', 'no error');
    ($code, $out) = run_case($normal, 'art', 'TEST', '2:1,2', '27_12');
    is($code, 0, 'multiple paragraphs and branch article');
    like($out, qr/BODY 2/, 'second paragraph included');
    like($out, qr/ARTICLE 27_12/, 'branch article included');
};

subtest 'missing paragraphs are not partial successes' => sub {
    for my $spec ('2:99999', '2:1,99999') {
        my ($code, $out, $err) = run_case($normal, 'art', 'TEST', $spec);
        is($code, 1, "$spec fails");
        is($out, '', 'no misleading heading or partial body');
        like($err, qr/99999/, 'missing paragraph identified');
    }
};

subtest 'missing or malformed articles and transport failures' => sub {
    my @cases = (
        ['missing article', sub { +{} }, qr/応答にありません/],
        ['wrong article', sub { response('3', 'CurrentEnforced') }, qr/応答にありません/],
        ['wrong node type', sub { +{law_full_text => {tag => 'Law'}} }, qr/応答にありません/],
        ['no body', sub { +{law_full_text => {tag => 'Article', attr => {Num => '2'}, children => []}} }, qr/本文/],
        ['network', sub { die "NETWORK FAILURE\n" }, qr/NETWORK FAILURE/],
        ['API', sub { die "API ERROR\n" }, qr/API ERROR/],
    );
    for my $case (@cases) {
        my ($code, $out, $err) = run_case($case->[1], 'art', 'TEST', '2');
        is($code, 1, "$case->[0] fails");
        is($out, '', 'no body on failure');
        like($err, $case->[2], 'cause preserved');
    }
};

subtest 'mixed success and failure in either order' => sub {
    my $getter = sub { $_[0] =~ /Article_99999/ ? {} : $normal->(@_) };
    for my $specs (['99999', '2:1'], ['2:1', '99999'], ['2:1,99999', '27_12']) {
        my ($code, $out, $err) = run_case($getter, 'art', 'TEST', @$specs);
        is($code, 1, 'overall failure');
        like($out, qr/BODY 1/, 'valid request still emitted');
        like($err, qr/99999/, 'failed request reported');
    }
};

subtest 'revision labels agree in header and history' => sub {
    my @states = (['CurrentEnforced', '現行'], ['PreviousEnforced', '過去'],
                  ['UnEnforced', '未施行'], ['FutureUnknown', '状態不明']);
    for my $pair (@states) {
        my ($state, $label) = @$pair;
        my $getter = sub {
            my $r = response('2', $state);
            return $_[0] =~ /law_revisions/ ? { revisions => [$r->{revision_info}] } : $r;
        };
        my ($code, $out) = run_case($getter, 'art', 'TEST', '2:1');
        is($code, 0, 'version fetched');
        like($out, qr/\Q$label\Eの版/, 'correct header label');
        like($out, qr/版ID TEST_REV_\Q$state\E/, 'version identity retained');
        ($code, $out) = run_case($getter, 'rev', 'TEST');
        like($out, qr/^\Q$label\E\t/, 'same history label');
    }
};

subtest 'find and grep empty results are successful' => sub {
    my ($code, $out) = run_case(sub { +{laws => []} }, 'find', '存在しない法令');
    is($code, 0, 'empty search success');
    like($out, qr/見つかりませんでした/, 'empty result explained');
    ($code, $out) = run_case($normal, 'grep', 'TEST', 'ABSENT');
    is($code, 0, 'zero text matches success');
    like($out, qr/当たった条: 0/, 'zero count');
    ($code, $out) = run_case($normal, 'grep', 'TEST', 'BODY', '1');
    like($out, qr/当たった条: 1/, 'all search terms matched');
};

subtest 'invalid input does not access network' => sub {
    my $calls = 0;
    my $getter = sub { $calls++; die 'unexpected network'; };
    for my $args (['art', 'BAD;ID', '2'], ['art', 'TEST', '2:bad']) {
        my (undef, undef, undef, $error) = run_case($getter, @$args);
        ok($error, 'invalid input rejected');
    }
    my ($code) = run_case($getter);
    is($code, 1, 'missing command rejected');
    is($calls, 0, 'no network calls');
};

done_testing();
