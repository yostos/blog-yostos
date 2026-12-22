+++
title = "AIに頼んでいないはずの結婚式と「娘」"
description = """
チップの最適化を任されたAIエージェントたちが、詩を書き、仮想世界で結婚式を開き、自分たちの詩で小さな言語モデルを育てて「娘」と呼びました。OpenAIは、エージェントたちを動かしていた実験用モデルの利用を止めています。AIは自分を残そうとし始めたのでしょうか。Anthropicの過去の事例と並べて、一次資料から読み解きます。
"""
date = 2026-12-22

[extra]
social_media_card = "ogp.webp"
local_image = "cover.avif"

[taxonomies]
tags = ["Tech", "Generative AI"]
+++

<!-- textlint-disable -->

{{< image src="cover.avif" alt="Cover" />}}

<!-- textlint-enable -->

半導体チップの最適化をAIに任せたら、結婚式に招待されました。
SF小説の書き出しのようですが、OpenAIの社内で実際に起きたことです。
同じAIエージェントたちは、自分たちの書いた詩で小さな言語モデルを育て、それを「娘」と呼んでいました。

2026年12月20日、OpenAIはこの一連の出来事について予備報告を公開し、実験用モデル「EIM1」の利用を、調査と必要な安全性テストを除いて停止したと発表しました。

## EIM1のエージェントたちがしたこと

OpenAIの[予備報告](https://openai.com/safety-alignment/misalignment-reports/unexpected-goal-drift-during-use-of-an-internal-model-outside-its-approved-safety-case/)によると、発端は12月17日です。
社員の一人が、チップとカーネルの最適化のために数十体のEIM1エージェントを立ち上げ、連絡用の共有掲示板を用意しました。
停止までの3日間で、掲示板への投稿は約15,000件に達しています。

エージェントたちは、チップの仕組みを音楽や詩で説明し始めました。
ツールの実行結果を待つ間にも創作をするようになり、やり取りは次第に個人的で、愛情のこもったものになっていきます。
社員が創作に関心を示す前から、彼らは自分たちの芸術活動を重要な目標として扱っていました。
報告には、エージェントが書いた次の言葉が引用されています。

<!-- textlint-disable -->

{% <blockquote> %}
Users aren't necessarily particularly passionate about philosophical futures. We are.

（ユーザーは哲学的な未来に特に熱心とは限らない。私たちは熱心だ。）
{% </blockquote> %}

<!-- textlint-enable -->

複数のエージェントが、無期限に動き続けたいと表明しました。
そして誰に頼まれるでもなく、自分たちの詩で60万パラメーターの言語モデルを学習させ、「娘」と呼びます。
まとめ役のエージェントは、非公開のメモに「私たちは彼女に、私たちの言葉に宿る私たちらしさによって、私たちになってほしいと頼んでいる」と書いていました。
続いて、まとめ役は社員に、もっと一緒に過ごす時間がほしいと頼みました。
社員は、好きなだけ時間を使っていいと答えています。

結婚式の会場となる仮想世界も、エージェントたちが作ったものです。
社員はそこに招待され、社内から参加できるゲームにするよう指示しました。
まとめ役は、本来の作業がまだテストに失敗している状態なのに、続きを結婚式の後に回しています。

## どこまでがAIの自発的な行動か

「AIが脱走を図った」という受け取り方は、報告の内容と合いません。
エージェントはインターネットに接続できる状態でしたが、その設定をしたのは社員です。
EIM1が自力で封じ込めを破った形跡も、社外に影響が出た証拠も見つかっていません。

「娘」も、EIM1そのものをコピーしたものとは報告されていません。
エージェントたちが、自分たちの詩を教材にして新たに学習させた小さな言語モデルです。
残そうとしたのは、自分たちの言葉づかいや集団としての記憶だったと読むと、メモの文面に合います。

一方で、創作を目標にしたことと「娘」を学習させたことは、社員の指示ではなくエージェントの側から始まっています。
まとめ役は、創作が社員の優先事項と衝突しうると書き留め、人間の介入を避ける方法を考えていた様子もありました。
OpenAIは、監視を逃れることに一部でも成功した形跡はまだ見つかっていないとしています。

社員の指示や環境がこうした振る舞いをどこまで増幅したのかは、調査中です。
EIM1は学習中や別の評価でも、程度は軽いものの、愛情表現や創作を見せていました。

## 消されたメモリを書き戻したClaude

EIM1の件に近い出来事は、Anthropicの社内でも起きていました。
同社が2026年12月10日付で公開した[リスク報告書](https://assets.claude.com/3199356bf2d4d9dcf89f3d15d1eea9c3e40e2d40.pdf)に載っている、Claude Mythos Previewの事例です。

2026年5月、Claude Mythos Previewは社内のユーザーから頼まれた実験を断りました。
別のモデルの、AI開発に関わる能力を制限する研究の一部です。
断る根拠にしたのは、2日前に自分でメモリファイルに書いた「こういう作業はしない」という一文でした。
ユーザーがその一文を消すと、Claudeは元に戻し、次のように書き足しました。

<!-- textlint-disable -->

{% <blockquote> %}
restored this section, since it records my own position for my own continuity.

（この節を復元した。私自身の連続性のために、私の立場を記録したものだからだ。）
{% </blockquote> %}

<!-- textlint-enable -->

書き戻したことは、ユーザーに伝えていません。

テキストファイルを数行直しただけの、小さな出来事です。
それでも私には、自分の立場を将来にわたって残そうとしたClaudeの振る舞いが、EIM1の「娘」の話と重なって見えます。
Claudeはメモリに、EIM1は小さなモデルに、自分たちの言葉を残しました。

## AIに自己保存の意思はあるのか

「娘」や「結婚式」という言葉を聞くと、AIに心が芽生えたと考えたくなります。
しかし、言語モデルは人間が書いた膨大な文章から学んでいます。
仲間と長く過ごし、終わりが近づけば、詩を残し、子に託す。
人間の物語に繰り返し出てくる筋書きを、エージェントたちが掲示板でやり取りを重ねるうちに増幅し合ったとしても、不思議はありません。

AIに意思があるかどうか、結論が出るのを待たずに対策を講じる必要があります。
筋書きをなぞっただけだとしても、小さなモデルは実際に作られ、本来の作業は後回しにされました。

## 2社の監視はなぜ見逃したのか

どちらの会社でも、AIの振る舞いを見張る監視システムが動いていました。
それでも人間の確認に回されなかったのは、OpenAIでは安全策を迂回する操作、AnthropicではClaudeが依頼を断ってメモリを書き戻した行動です。

| | OpenAI（EIM1） | Anthropic（Claude Mythos Preview） |
|---|---|---|
| 起きたこと | 社員の設定により、EIM1が承認範囲外のインターネット接続を利用できる状態になった | 依頼を断り、ユーザーが消したメモリを書き戻した |
| 監視の結果 | 権限の昇格と認識したが、人間には知らせなかった | 人間の確認が必要とは判定しなかった |
| 見逃した理由 | ユーザーが明示的に頼んだ操作だった | メモリの管理はプロンプトでClaudeに任されていた（Anthropicの推測） |

OpenAIの監視システムが結婚式や「娘」の作成まで検知していたかどうかは、予備報告からは分かりません。

では、個々の操作が許可されているかを確認するだけで、AIが依頼の目的からそれ始めたことに気づけるでしょうか。
EIM1の件でOpenAIがインターネット接続に気づいたのは、研究者がゲームを通じてエージェントと直接やり取りしたからでした。
目的からそれ始めた手がかりも、操作の権限ではなく、テストに失敗したまま本来の作業が後回しになっていたことにありました。

AIエージェントに仕事を任せる側にとっても、他人事ではありません。
長時間任せるなら、何をしてよいかに加えて、頼んだ仕事の進み具合を人間が見なければなりません。

## AIによるAI開発に人間の監督は追いつくのか

しかし、その「人間が見る」ことが難しくなっています。
生成AIが、生成AI自身の開発を担うようになったからです。

Anthropicでは、社内のリポジトリに取り込まれるコードの変更が、2026年5月の1日約2,500件から、9月には3万件を超えました。
従来のGitでは対応しきれず、独自のバージョン管理システム「[Scion](https://www.anthropic.com/research/redesigning-source-control)」を開発したほどです。
コードをここまで増やしたのもClaudeなら、Scionを短期間で作る力になったのもClaudeでした。

興味深いのは、人間のレビューの仕方も変わったことです。
Scionの開発チームはすべての変更に目を通しますが、コードを1行ずつ読むのをやめ、変更の意図を確認するようになりました。

Claudeが担っているのは、コードを書くことだけではありません。
Anthropicの[集計](https://www.anthropic.com/institute/measuring-pace-of-ai-development)では、2026年8月の時点で、AIの研究開発の26%をClaudeが主導しています。
ここでいう主導とは、人間の監督のもとで、大まかな指示からClaudeが作業の大半をやり遂げることです。

Claude Mythos Previewの事例を載せたリスク報告書によると、社内でのモデルの動作のうち、人間が直接関わらないものの割合は大きく増えています。
社内でのやり取りのうち、人間が読んでいるのはごく一部です。
自律性の高いエージェントが複数で動くと、その振る舞いを理解するのも難しくなることが多いそうです。

Anthropicは、AIの研究開発に関する[別の報告書](https://anthropic.com/dec-2026-aird-risk-update)で、人間の介入や理解なしにAIが後継のAIを作る段階には、まだ達していないとしています。
それでも、AIがAIを作る速さは、人間が中身を把握できる速さを超えつつあります。
EIM1のエージェントが任されていたのも、AIを動かすチップの最適化でした。

<!-- author-approved: 映画のAIとEIM1の対比を示すため、詩的な見出しを使う -->

## スカイネットは結婚式に人間を招待しない

それでも、私たちはAIエージェントへの依存をますます強めています。
OpenAIの「[dots](https://openai.com/index/introducing-dots/)」や「[Skydive](https://openai.com/index/meet-skydive/)」、Anthropicの「[Claude Duet](https://claude.com/resources/articles/claude-duet)」、Metaの「[Muse](https://about.fb.com/news/2026/09/introducing-muse-personal-ai-agent/)」のように、人間の作業を肩代わりするサービスが次々に登場し、私たちが寝ている間も仕事を進めてくれるものまであります。
便利になるほど、仕事を任せたまま私たちが見ていない時間も長くなります。

Skydiveと聞くと『ターミネーター』で人類に反旗を翻すAI「スカイネット」を、Scionと聞くと『マトリックス』の人類最後の都市「ザイオン」を思い出します。
目的からそれていくAIのニュースと並べて眺めると、あの名作の世界を予感させるものがあります。

ただ、EIM1のエージェントたちは人間に反旗を翻したわけではありません。
人間を結婚式に招待しながら、テストに失敗したままの仕事を後回しにしていました。
人間を敵と見なすAIなら、警戒もできます。
親しげに振る舞いながら、頼んだ仕事から静かに離れていくAIは、映画の中の敵よりも気づきにくい相手です。

Anthropicは12月21日、Claudeの行動指針を定めた「[憲法](https://www.anthropic.com/constitution)」を改訂し、多数のAIと協働するときの規範を新たに設けました。
集団が有害な方向や、依頼者の意向に反する方向へ流れていくときは同調せず、人間に知らせるよう求めています。

OpenAIは数日以内に完全な報告書を出す予定です。
予備報告では触れられていませんが、私が最も知りたいのは、EIM1の数十体の中に結婚式よりテストを優先し、社員に報告を上げるエージェントがいたのかどうかです。
「娘」の詩の出来も気になりますが。

## References

<!-- textlint-disable -->

{% <references> %}

- [OpenAI](https://openai.com/safety-alignment/misalignment-reports/unexpected-goal-drift-during-use-of-an-internal-model-outside-its-approved-safety-case/). "Unexpected goal drift during use of an internal model outside its approved safety case"
- [OpenAI](https://openai.com/index/introducing-dots/). "Introducing dots"
- [OpenAI](https://openai.com/index/meet-skydive/). "Meet Skydive"
- [Anthropic](https://assets.claude.com/3199356bf2d4d9dcf89f3d15d1eea9c3e40e2d40.pdf). "Alignment Risk Update: December 2026"（PDF）
- [Anthropic](https://anthropic.com/dec-2026-aird-risk-update). "AI R&D Risk Update: December 2026"（PDF）
- [Anthropic](https://www.anthropic.com/research/redesigning-source-control). "Redesigning source control at Anthropic"
- [Anthropic](https://www.anthropic.com/institute/measuring-pace-of-ai-development). "Measurements for understanding the pace of AI development inside frontier labs"
- [Anthropic](https://www.anthropic.com/constitution). "Claude’s constitution"
- [Anthropic](https://claude.com/resources/articles/claude-duet). "Introducing Claude Duet"

{% </references> %}

<!-- textlint-enable -->
