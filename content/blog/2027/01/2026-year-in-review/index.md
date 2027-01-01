+++
title = "2026年をブログ記事で振り返る"
description = """
普段、生成AI、ドローン、ギター、ガジェットと思ったことを適当に書いているこのブログですが、
昨年は引きこもり生活に入ったこともあり247本の記事を書いていたようです。
これらの記事から、2026年を振り返ってみました。
"""
date = 2027-01-02T01:51:32+09:00

[extra]
social_media_card = "ogp.webp"
local_image = "cover.avif"

[taxonomies]
tags = ["Tech", "Weblog"]
+++

<!-- textlint-disable -->

{{< image src="cover.avif" alt="Cover" />}}

<!-- textlint-enable -->

<details>
<summary>Table of Contents</summary>

<!-- toc -->

</details>

明けましておめでとうございます。
昨年は247本も記事を書いているようです。折角なので、2026年をブログ記事で振り返ってみたいと思います。

<!-- more -->

## 生成AI

2026年は、会話ベースの生成AIから、AIエージェントに仕事を任せるスタイルへと劇的に変化した年でした。きっかけは、2025年5月22日に正式リリースされたClaude Codeです。2026年の前半はスキルや設定、「ハーネスエンジニアリング」が関心事でした。夏以降はエージェントに作業を任せる度合いが高まり、その作業を人間がどう確かめ、理解するかが問われていた気がします。

年初は、個人ではClaude Codeを中心にAIエージェントの活用が一気に進んだ時期でした。一方でリテラシーの低い組織の支援をしていたので、組織での生成AI活用や非エンジニア向けに、「2024年かよ」と言いたくなるような記事を書いていました。

- [Agent TeamsでMAGIシステムを討議民主制に進化させた](@/blog/2026/02/super-magi-agent-team-j/index.md)
- [上司に説明できる生成AIガイドライン - NIST AI RMF準拠Check List](@/blog/2026/01/genai-governance-checklist-release/index.md)
- [エージェント型AI組織導入の7つの前提条件 — ツールの前に土壌を整えよ](@/blog/2026/02/ai-agent-org-adoption-prerequisites/index.md)

夏はAWSとGoogle Cloudの認定試験を受験したので、その対策記事を書いています。
- [AWS Certified Generative AI Developer - Professional (AIP-C01) を3週間・20時間の学習で取得する](@/blog/2026/08/aip-c01/index.md)
- [Google Cloud Generative AI Leader（GAIL）認定を4時間の学習で取得する](@/blog/2026/09/gail-certification/index.md)

秋以降はAIエージェントの利用が日常になり、開発だけでなく、自身の財務管理や情報収集、映像制作にまで活用が広がりました。

- [3年落ちのRaspberry PiとClaude Codeで時事トレンド日報を作る](@/blog/2026/11/bluesky-trends-digest/index.md)
- [Claude CodeにOSSとスキルを足したら、コマンドラインがプロ級の動画スタジオになった](@/blog/2026/12/claude-code-drone-video/index.md)
- [OpenMontageで自分のカバー曲のミュージックビデオを作ってみた](@/blog/2026/12/openmontage-music-video/index.md)

## セキュリティ

2025年はアサヒグループHDのランサムウェア事件が問題になりました。2026年もセキュリティ事件は多かったのですが、10月から様子が一変したように思います。大規模な情報漏えいや不正アクセス、PHPの深刻な脆弱性が立て続けに起き、記事もその解説が続きました。11月には、普段使っている1Passwordまで侵入を受けています。保管庫は無事でしたが、すべての鍵を1か所に預けてよいのかが気になり、重要なサービスをYubiKeyで守る使い分けを整理しました。

- [相次ぐ情報漏えいは異常事態か](@/blog/2026/10/data-breach-surge-october-2026/index.md)
- [高市首相が「大至急」と呼びかけるPHPの脆弱性PHP2Shellとは](@/blog/2026/10/php2shell-critical-rce/index.md)
- [1Passwordが破られても重要なサービスを守るYubiKeyの使い方](@/blog/2026/12/yubikey-outside-1password/index.md)

## クラウド

個人サイトの引っ越しを進めた1年でした。

移行の理由は、Next.js、TypeScript、Amazon Amplifyで構築した個人ブログを1年ほど運用して、飽きてきたことです。
年明けにAWSでの運用をやめ、2月にはCloudflare Workersへ移っています。
また、Cloudflare Workers AIとVectorizeを使ったRAGのQ&Aページや、Pagefindによるサイト内検索も実装しました。
Cloudflareでは、これらが無料プランで収まっています。


- [ブログをZolaに移行、AWSの後始末](@/blog/2026/01/blog-to-zola-aws-cleanup/index.md)
- [Cloudflare無料プランだけで個人サイトのセキュリティが完結した話](@/blog/2026/02/cloudflare-benefits/index.md)
- [Cloudflare Workers AI + Vectorize で RAG](@/blog/2026/03/ask-my-digital-double/index.md)

## ドローン

念願だった、本格的なFPV飛行を始めた年です。

選んだのは、春に発売された最新のAvata 360ではなく、一世代前のAvata 2でした。自分の手で自由に飛ばせるマニュアルモード(Acro Mode)があったからです。

- [今更ながら、DJI Avata 2導入](@/blog/2026/04/dji-avata2/index.md)
- [DJI Avata 2 シネマティック設定ガイド](@/blog/2026/04/dji-avata2-cinematic/index.md)
- [DJI Avata 2 - 夜明けの九十九里浜](@/blog/2026/05/kujukuri/index.md)

## ギター

洋楽と邦楽の両方を弾きました。高中正義さんのアルバム『虹伝説』の全曲カバーが見えてきました。
機材は、YAMAHA SG-175や、同じYAMAHAのエレガットNTX-1200Rにまでつい手を広げ、エフェクターも相変わらず激しく入れ替えていました。

- [高中正義 『虹伝説』から「Thunder Storm」を弾いてみた](@/blog/2026/12/thunder-storm/index.md)
- [YAMAHA SG-175 ── SGの原点を弾く](@/blog/2026/06/yamaha-sg-175/index.md)
- [ハイエンドを捨てた2026年のエフェクターボード](@/blog/2026/06/guitar-effectors/index.md)

## ツール

長年使ってきた道具を見直した年でした。OSの変化やサブスクリプション化で、バックアップや画像編集の定番だったアプリが、これまでどおりには使えなくなったためです。一方で、昔の道具にも戻りました。エディタは十数年ぶりにEmacsへ戻し、設定を解説する連載まで書いています。出番のなかったRaspberry Piは家庭内サーバーとして復活し、年末には持ち運べるEmacs専用機も組み立てました。

- [Macバックアップ戦略・改訂版](@/blog/2026/06/mac-backup/index.md)
- [生成AIの時代だからこそのEmacs](@/blog/2026/10/migrate-to-emacs/index.md)
- [3年落ちのRaspberry Pi 4は家庭内サーバーとして使い物になるか](@/blog/2026/11/raspberry-pi/index.md)

## まとめ

引きこもり生活に入ったこともあり、2025年と比較すると2026年の記事数は1.5倍に増えました。

2026年は生成AIが人々の生活に浸透していった年だと思いますが、このブログでは生成AI関連記事が占める割合は13%から12%へわずかに下がりました。生成AIは記事の題材から、使うのが当たり前の道具に変わったのだと思います。

読み返して意外だったのは、AIに任せることが増えた年に、自分の手を動かす趣味にも時間をかけていたことです。ドローンは自分で操縦できるマニュアルモードを決め手に選び、ギターは相変わらず自分で弾いています。任せられることが増えた分、自分でやりたいこともはっきりしました。

読んでくださる方がほぼ皆無のこのサイトですが、2027年も生成AI、IT全般、ガジェット、ドローン、ギターについて語っていきたいと思います。今年こそアルバム『虹伝説』のカバーを完成させたいものです。
