# プラットフォーム規約（法律ではないが、実際の制約になりやすい）

## 目次

- VRChat
- BOOTH / pixiv
- Apple App Store Review Guidelines
- Google Play Developer Program Policies
- Steam（Steamworks）
- X API
- YouTube API Services
- OpenAI／Anthropic の利用ポリシー

この節は全体が未確認。2026-12-05 に各社の公式ページを要約ツール経由で読んだ物で、条項番号・数字・日付は原文で確かめていない。報告に条項や数字を書く前に、必ず下の URL の原文を開く。

### VRChat

- 利用は13歳以上（13〜17歳は保護者の同意）。Creator Economy の Seller は18歳以上で申請・承認が必要
- 収益化：別契約のない商用利用は不可（ToS §12）。販売は VRChat が認めた機能（Creator Economy、VRChat Credits）で。Credits の外部売買・換金は禁止
- 外部課金（Patreon 等）は一律禁止ではないが、Seller は同等の物を Creator Economy でも提供する義務があり、外部価格への誘導は不可。有料エリアの入場制限には理由の表示か購入手段の提示が必要（CE Content Guidelines）
- 賭博：現実の通貨が絡む抽選・くじ・カジノ型イベント、商業賭博の宣伝は禁止
- Content Warnings ラベル5種（Sexually suggestive / Adult language and themes / Graphic violence / Excessive gore / Extreme horror）は該当すれば付ける義務。ラベルを付けても禁止コンテンツは不可。権利のない素材（リップ素材）は不可、繰り返すとアカウント停止
- URL：https://hello.vrchat.com/legal 、 https://hello.vrchat.com/community-guidelines 、 https://hello.vrchat.com/creator-guidelines 、 https://hello.vrchat.com/legal/economy 、 https://creators.vrchat.com/economy/guidelines/
- 更新日：ToS 2026-11-10 発効、Creator Guidelines 2026-10-06、CE Content Guidelines 2026-11-23
- 未確認：Seller でない人のワールドでの外部支援連動の扱い、ルートボックス型販売の明文規定

### BOOTH / pixiv

- 自分が創作に関与していない商品の登録は禁止（BOOTH 個別規約 7条）。他人の素材を含む 3D モデルは、第三者の権利を侵害しない保証（5条）に関係
- BOOTH を介さない直接取引とその勧誘、外部サイトへの誘導が主の商品は禁止
- 成人向けは R-18 設定が必須。性器等の隠蔽処理が必要。実写・写実的表現が主体の物は登録できない場合あり（ガイドライン）
- AI 生成：一律禁止ではない。写真と見分けがつかない R-18 画像は禁止商品。特定の作家・作品への依拠性が高い物、大量・連続出品は非公開・停止の対象（お知らせ）。AI 生成の申告義務の有無は未確認
- サービス利用料 5.6% + 45円（2025-10-28 から）。事業者情報の登録と特定商取引法等の遵守義務
- URL：https://policies.pixiv.net/ 、 https://booth.pm/guidelines 、 https://booth.pm/announcements/646 、 https://booth.pm/announcements/828
- 更新日：共通規約 2026-06-22 改定、BOOTH 個別規約 2026-11-12 改定（改定内容は未確認）、ガイドライン 2026-07-08 改定

### Apple App Store Review Guidelines

- アプリ内で機能・コンテンツ・通貨を解放するなら App 内課金（IAP）が原則必須（3.1.1）。ランダム型アイテム（ルートボックス）は購入前に種類ごとの確率を表示（3.1.1）
- 日本向けの例外（スマホソフトウェア競争促進法の全面施行後）：日本配信の iOS アプリは、アプリ内の代替決済と Web へのリンクアウトが可能。エンタイトルメントの申請、IAP の同時提示、未成年向けの制限、Apple への手数料あり（率は原文で確認）
- UGC・AI 生成アプリ：フィルタ、通報と対応、ブロック、連絡先の公開が必要（1.2）
- アカウント作成があるならアプリ内でアカウント削除（5.1.1(v)）。個人データを第三者 AI に渡すなら明示と事前同意（5.1.2(i)）。プライバシーポリシーとプライバシーラベルは必須
- URL：https://developer.apple.com/app-store/review/guidelines/ 、 https://developer.apple.com/support/app-distribution-in-japan/
- 更新日：ガイドライン 2026-10-16

### Google Play Developer Program Policies

- 有料アプリとアプリ内デジタル購入は Play Billing が原則必須（Payments ポリシー）。ランダム型アイテムは購入前に確率を明示
- 日本：2026-09-30 から billing choice program（Play Billing と並べて代替課金・外部 Web リンクを提示可）。旧 external payments program は 2027-03-31 より後に廃止予定。手数料体系も変更（率は原文で確認）
- UGC：利用規約への同意、禁止内容の定義、モデレーション、アプリ内の通報とブロック。生成 AI アプリはアプリ内の通報機能が必須（AI-Generated Content ポリシー）
- アカウント削除：アプリ内の削除経路と Web の削除リンクの両方
- 個人の新規開発者アカウント（2023-11-13 より後に作成）：12人以上・14日間連続のクローズドテストが本番公開の条件。収益化すると開発者の住所が公開される扱いあり（ヘルプ間で記載に差、未確認）
- 対象 API レベル：2026-08-31 から新規・更新は API 36 以上
- URL：https://support.google.com/googleplay/android-developer/answer/9858738 （Payments）、 /answer/17161464 （billing choice）、 /answer/9876937 （UGC）、 /answer/13985936 （AI 生成）、 /answer/13327111 （アカウント削除）、 /answer/14151465 （テスト要件）、 /answer/11926878 （target API）
- 更新日：各ページに記載なし

### Steam（Steamworks）

- コンテンツ調査で生成 AI の利用を申告：Pre-Generated（開発中に作って同梱）と Live-Generated（実行中に生成。違法な出力を防ぐ仕組みの説明が必要）。対象はプレイヤーが触れる出荷物で、コード補助などの開発ツール利用は対象外
- 成人向け内容はビルドに含む物をすべて申告。実在の人物の性的画像は不可。Live 生成の成人向け性的コンテンツは不可
- 決済事業者・カード会社等の基準に反し得る内容、暗号資産・NFT を発行・交換する物、権利のない素材は不可
- Steam Direct 料金は1本100ドル（返金なし、売上が一定額に達すると回収可）
- URL：https://partner.steamgames.com/doc/gettingstarted/contentsurvey 、 https://partner.steamgames.com/doc/gettingstarted/onboarding 、 https://partner.steamgames.com/doc/gettingstarted/appfee
- 更新日：記載なし。現金賭博・ルートボックスの明文規定は未確認

### X API

- 料金は従量課金（前払いクレジット）。無料枠の記載は料金ページにない（旧 Free/Basic/Pro の扱いは未確認）
- X のコンテンツで基盤モデルを学習・微調整することは禁止（Developer Agreement）。再配布にも制限
- 削除要請には24時間以内に対応、X 側で消えた内容は手元でも消す。自動リプライ・自動 DM は事前の同意が必要。用途の大きな変更は届け出る
- URL：https://docs.x.com/developer-terms/agreement 、 https://docs.x.com/developer-terms/policy 、 https://docs.x.com/x-api/getting-started/pricing
- 更新日：Developer Agreement 2026-04-27

### YouTube API Services

- 動画・音声のダウンロード、保存、音声と映像の分離は、事前の書面承認なしでは不可。プレーヤーや広告の改変も不可（Developer Policies）
- 保存した API データは30日以内に更新か削除。同意の取り消しには7日以内に削除で対応
- YouTube 利用規約へのリンク、Google プライバシーポリシーへの言及、自前のプライバシーポリシーが必要。クォータ増枠には監査
- URL：https://developers.google.com/youtube/terms/api-services-terms-of-service 、 https://developers.google.com/youtube/terms/developer-policies
- 更新日：取得した本文に記載なし

### OpenAI／Anthropic の利用ポリシー

- OpenAI：免許が必要な個別助言（法律・医療等）を有資格者の適切な関与なしに提供することは不可。政治キャンペーン、本人の同意のない肖像・声の利用、未成年を危険にさらす利用は禁止。API の出力は顧客に帰属、出力で競合モデルを開発することは不可
- Anthropic：高リスク分野（法律、医療、金融、雇用等）は、資格のある人による実質的な確認と、AI が関与したことの開示が条件。消費者向けチャットボットは AI であることを開示。未成年は18歳未満。実在人物のなりすまし、選挙での虚偽情報、性的コンテンツ生成は禁止。競合モデルの学習・無承認の再販は不可
- advice-tech.md の医師法・弁護士法の節と重なる。法律上は問題がなくても、API 規約で止まる場合がある
- URL：https://openai.com/policies/usage-policies/ 、 https://openai.com/policies/services-agreement/ 、 https://www.anthropic.com/legal/aup 、 https://www.anthropic.com/legal/commercial-terms
- 更新日：OpenAI Usage Policies 2026-11-20 発効表示、Anthropic Usage Policy 2026-11-12 発効

**確認日**：2026-12-05
