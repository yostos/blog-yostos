+++
title = "Cloudflare Workers AI ：RAG 回答モデルを Llama 3.3 から Gemma 4 に移行"
description = """
以前抑えたはずの、中国語が混じった回答が、Workers AI で動かしている Q&A ページに再び出ました。回答を作る Llama 3.3 を使い始めてからの9か月で、Workers AI のモデルは入れ替わっています。今のモデルは、いまも最良なのでしょうか。本番と同じ流れで比べた結果と、モデルの見直し方をまとめます。
"""
date = 2026-12-08

[extra]
social_media_card = "ogp.webp"
local_image = "cover.avif"

[taxonomies]
tags = ["Tech", "Generative AI"]
+++

<!-- textlint-disable -->

{{< image src="cover.avif" alt="Cover" />}}

<!-- textlint-enable -->

ブログの記事を材料にして、私のペルソナで質問に答えるQ&Aページ「[Ask My Digital Double](https://ask.codedchords.dev)」を運用しています。久しぶりに確認してみると、システムプロンプトで抑えていたはずの、中国語が混じった回答というLlama 3.3の悪癖がやはり出ていました。

## 今のモデルは最良なのか

仕組みは記事「[Cloudflare Workers AI と Vectorize で作った RAG](@/blog/2026/03/ask-my-digital-double/index.md)」で説明しています。
当時Cloudflareで使えたモデルの中では、この仕組みに合うモデルとして `@cf/meta/llama-3.3-70b-instruct-fp8-fast`（`max_tokens: 512`）が妥当だと考えていました。
その後、2026年4月にGemma 4がWorkers AIへ加わりました。中国語が混じる癖も気になっていたので、回答を生成するモデルの差し替えを検討することにしました。

Cloudflareの公開ドキュメントで、モデル一覧（2026-08-12更新）と料金表（2026-11-18更新）を確かめました。

- Llama 3.3 70Bは今も提供中で、廃止の予定も告知されていない
- Llama 3.3は2024年12月に出たモデルで、一覧の中では古い部類に入る
- 料金は100万トークンあたり入力 $0.293、出力 $2.253で、出力が割高
- 日本語対応を明記したテキスト生成モデルは一覧に見当たらず、日本語の出来は試して確かめるしかない

比較の候補は次の3つです。

| モデル | 入力 / 出力（$/100万トークン） | 備考 |
|---|---:|---|
| `@cf/meta/llama-3.3-70b-instruct-fp8-fast` | 0.293 / 2.253 | 見直し前のモデル |
| `@cf/google/gemma-4-26b-a4b-it` | 0.10 / 0.30 | 処理のたびに一部の専門家だけを動かす方式（MoE）で、全体26Bのうち動くのは4B。安い |
| `@cf/openai/gpt-oss-120b` | 0.35 / 0.75 | 大きめのモデル。考えてから答える型。考える段階あり（既定の設定） |

Qwen、GLM、Kimi、DeepSeekなど中国のモデルは、中国語が混じりやすいと考え、今回は比較の対象から外しました。

<!-- author-approved: 実験の手順とスクリプトのコードを含む節のため見出しを残す -->

## 本番と同じ流れで3つのモデルを比べる

本番と同じ流れ（BGE-M3、Vectorize、ペルソナと参考記事、生成）をCloudflareのREST APIで再現するスクリプトを作り、3つのモデルに同じ4つの質問を2回ずつ送りました。`max_tokens` は1024です。

スクリプトの要点は次のとおりです。

```javascript
const API = `https://api.cloudflare.com/client/v4/accounts/${ACCOUNT}`;

async function retrieve(question) {
  const emb = await cf("/ai/run/@cf/baai/bge-m3", { text: [question] });
  const r = await cf(`/vectorize/v2/indexes/${INDEX}/query`, {
    vector: emb.data[0], topK: 5, returnValues: false, returnMetadata: "all",
  });
  return r.matches.filter((m) => m.score >= 0.3);
}

// 各モデルに同じシステムプロンプトと質問を送る
const result = await cf(`/ai/run/${model}`, {
  messages: [{ role: "system", content: system }, { role: "user", content: q }],
  max_tokens: 1024,
});
```

<!-- author-approved: 比較の結果の前に、考える段階の仕様を独立して示すため見出しを残す -->

## Gemma 4 の考える段階の扱い

Gemma 4は答える前に考える型のモデルです。考えている途中の文章も `max_tokens`（1回の回答で書き出してよい量の上限）に数えられるので、上限が小さいと考えるだけで使い切り、本文を書く前に打ち切られます。そのため使い方に注意が要ります。応答の `reasoning_content` に考えている途中の文章が入り、`content` が本文です。

このQ&Aは考える段階が不要なので、`chat_template_kwargs: { enable_thinking: false }` を付けて、考える段階を止め、すぐに本文を返すようにしました。

## 比較の結果

各モデル8回答の結果です。ペルソナでは、回答の長さの目安を200〜300文字にしています。

| モデル | 応答時間 | 文字数 | 中国語の混入 | 所見 |
|---|---|---:|---:|---|
| Llama 3.3 70B（見直し前） | 4.5〜12秒 | 201〜821 | 0/8 | 内容は正確だが、記事をほぼそのまま写す。長すぎることが多い |
| Gemma 4 26B（考える段階を止める） | 1.8〜6秒 | 299〜426 | 0/8 | 速く、長さが目安に近い。要約がうまく、ペルソナの口調も自然。毎回、最後に読み手への質問を返す |
| gpt-oss-120b | 3.7〜17.8秒 | 295〜507 | 0/8 | 情報を詰め込みすぎ。Markdown の太字を多用し、参考記事の見出しラベル（「参考1」）をそのまま出す。記事にない内容の誤りもある |

文字数とまとまりでは、Gemma 4がいちばんペルソナの指示に近い結果でした。料金も、Llama 3.3の約34%（入力）と約13%（出力）です。gpt-oss-120bはMarkdownの太字（`**…**`）を多用しました。画面は回答をプレーンテキストとして表示するので、記号がそのまま出てしまいます。

今回の24回答では、中国語は混じりませんでした。ただ本番で確認した2問のうち1問で混じったので、この回数で「起きない」とは言えません。また、Gemma 4は8回答すべての最後で「あなたは〜ですか？」と読み手に質問を返しました。このQ&Aは一問一答で会話を続けられないので、これは困ります。

## 考える段階を止めると品質は下がるか

比較検証では、Gemma 4の考える段階を止めて回答させました。考える段階は回答の質を上げるために付いている機能なので、止めたことで回答の質が下がっていないかが気になります。

そこで、考える段階を有効にし、考えるための余裕を見て `max_tokens` を4096に増やして、同じ4問を試しました。応答時間は19〜34秒で、止めた場合（2〜6秒）の5倍ほどです。内容の正確さはほとんど変わらず、口調の味付けが増えて、記事にない比喩が混じりました。考えた分も出力トークンとして課金されます。

考える段階が効くのは、計算や論理など推論を積み重ねる質問です。このQ&Aの仕事は、渡した記事を要約してペルソナの口調で答え直すことで、答えの材料はプロンプトの中にすべてあります。そこで、考える段階は止めてよいと判断しました。

## モデルの変更で書き換えたコード

Workers側で変えたのは、`env.AI.run()` を呼ぶ部分です（`src/worker/index.ts`）。新しい `generateAnswer()` は、回答の生成を次の `generate()` に任せ、返った回答から末尾の問いかけを取り除きます。

```diff
-    const llmResult = await env.AI.run("@cf/meta/llama-3.3-70b-instruct-fp8-fast", {
-      messages: [
-        { role: "system", content: systemPrompt },
-        { role: "user", content: question },
-      ],
-      max_tokens: 512,
-    });
-
-    const answer = (llmResult as { response?: string }).response || "回答を生成できませんでした。";
+    const answer = (await generateAnswer(env, systemPrompt, question)) || "回答を生成できませんでした。";
```

```typescript
const LLM_MODEL = "@cf/google/gemma-4-26b-a4b-it";

async function generate(env: Env, systemPrompt: string, question: string): Promise<string> {
  const result = await env.AI.run(LLM_MODEL, {
    messages: [
      { role: "system", content: systemPrompt },
      { role: "user", content: question },
    ],
    max_tokens: 512,
    // 考える段階を有効にすると、思考だけで max_tokens を使い切って本文が空になることがある
    chat_template_kwargs: { enable_thinking: false },
  });
  const content = (result as { choices?: { message?: { content?: string | null } }[] })
    .choices?.[0]?.message?.content;
  return (content || "").trim();
}
```

モデル名を替えるだけでは済まず、考える段階の扱いと応答の形が変わりました。

- 考える段階: `chat_template_kwargs: { enable_thinking: false }` を付けて止める
- 応答の取り出し方: Llama 3.3は `response` に文字列で返したが、Gemma 4はOpenAIのChat Completions APIと同じ形で返し、本文は `choices[0].message.content` にある

比較で見つかった、読み手への問いかけで終わる癖には、プロンプトとコードの両方で対処しました。システムプロンプトの末尾で、参考記事のあとにもう一度ルールを示します（`src/worker/prompt.ts`）。ペルソナの回答ルールはシステムプロンプトの先頭にあり、その後ろに長い参考記事が続くと、ルールが遠くなって効きにくいためです。

```text
## 最重要ルール（必ず守ること）
- 回答は200〜300文字程度に収めること
- この仕組みは一問一答であり、会話を継続できない。読み手への質問・問いかけ・意見を求める文（「〜ですか？」「〜でしょうか？」「どう思いますか？」など）は絶対に書かないこと
- 回答は言い切りの文で終えること
```

それでも残った問いかけは、コードで末尾から取り除くようにしています。

```typescript
const QUESTION_END = /[?？]\s*$/;

// 末尾に残った問いかけの文を取り除く（文が1つしかない場合は残す）
export function stripTrailingQuestions(text: string): string {
  const sentences = text.trim().split(/(?<=[。！？!?])/);
  while (sentences.length > 1 && QUESTION_END.test(sentences[sentences.length - 1])) {
    sentences.pop();
  }
  return sentences.join("").trim();
}
```

## Workers AI のモデルの見直し方

Workers AIのカタログは、更新が活発です。3月に最初の記事を書いてから今回までに、2026年4月のGemma 4に続いて、Kimi K2.6（4月）、Kimi K2.7 Code（6月）、GLM-5.2（6月）が加わっています。古いモデルが廃止される告知も出ています。3月に妥当だった選択が、今は最良とは限りません。定期的にモデル一覧を見直して、自分の用途の質問を同じ条件で比べることをお勧めします。

確認はClaude Codeに任せています。リポジトリを調べさせれば、今使っているモデルと、そのモデルに切り替えた日も分かります。指示の例は、次のとおりです。

```text
このリポジトリのコードとgitの履歴を調べて、回答の生成に使っているWorkers AIのモデルと、そのモデルに切り替えた日を特定して。
Cloudflare Workers AIのchangelog、modelsページ、料金ページを読んで、その日以降に追加・廃止されたテキスト生成モデルを一覧にして。changelogに載っていないモデルも含めて、追加日が分からないものはその旨を書いて。
今のモデルの廃止予定の有無と、乗り換え候補を、料金とコンテキスト長を添えて挙げて。
```

実際にこの指示を出した結果の例は、次のとおりです。

<details>
<summary>実行結果の例</summary>

> 1. 現在のモデルと切り替え日
>
> - モデル: @cf/google/gemma-4-26b-a4b-it(src/worker/index.ts:25 の LLM_MODEL)
> - 切り替え日: 2026-12-07。コミット 698cd50(JST 10:56)で、前のモデルは @cf/meta/llama-3.3-70b-instruct-fp8-fast でした。git log -S'@cf/' で確認しました。
> - 未コミットの変更: CHANGELOG.md と src/frontend/index.html に、免責文のモデル名を Llama から Gemma に直す修正があります。ブログ記事(2026/03)は旧モデルの記述のままで、これは記事の時点では正しい内容です。
>
> 2. 2026-12-07 以降のテキスト生成モデルの追加・廃止
>
> 確認できた追加・廃止はありません。 ただし、この結果はデータ側に問題があります。
>
> - changelog ページの最新エントリは 2026-06-16(GLM-5.2 追加)で、12 月の記載はありません。ページ内の dateModified(2026-04-21)も最新エントリと合っておらず、更新が止まっているようです。
> - models ページと料金ページには、changelog に載っていないモデルがあります。例は glm-5.3、glm-5.3-flash、deepseek-v4-flash-0731、deepseek-v4-pro-0813、deepseek-v4.1-flash-1017、inkling-2-small です。追加日はどのページにも書かれていません。名前に付いた日付から推測すると、いずれも 12-07 より前です。
> - 廃止予定の専用ページ(/platform/deprecations/)は 404 でした。
>
> 12-07 以降の動きは、Cloudflare のダッシュボードかモデル詳細ページで直接確認してください。
>
> 参考として、Gemma 4 を含む直近の動きは次のとおりです。
>
> | 日付 | 内容 |
> |---|---|
> | 2026-04-04 | 追加: gemma-4-26b-a4b-it |
> | 2026-04-20 | 追加: kimi-k2.6 |
> | 2026-05-30 | 廃止: llama-3.1-8b/70b、llama-3-8b、gemma-3-12b-it、mistral-7b 系など多数(kimi-k2.5 は k2.6 へ自動エイリアス) |
> | 2026-06-12 | 追加: kimi-k2.7-code |
> | 2026-06-16 | 追加: glm-5.2 |
> | 2026-11-20 | 廃止: qwen3-30b-a3b-fp8(モデルページの表示のみ。changelog には記載なし) |
>
> 3. 現行モデルの廃止予定と乗り換え候補
>
> Gemma 4 26B A4B の廃止予定: モデルページに記載はありません。
>
> 料金とコンテキスト長: 入力 $0.10 / 出力 $0.30(100万トークンあたり)、コンテキスト 256K です。Function calling、Reasoning、Vision、Batch に対応しています。
>
> 乗り換え候補は次のとおりです。料金は入力/出力、100万トークンあたりです。
>
> | モデル | 料金 | コンテキスト | 備考 |
> |---|---|---|---|
> | @cf/zai-org/glm-4.7-flash | $0.06 / $0.40 | 131K | 100 以上の言語に対応と説明。最安クラス |
> | @cf/openai/gpt-oss-20b | $0.20 / $0.30 | 記載なし | 軽量・低遅延向け |
> | @cf/openai/gpt-oss-120b | $0.35 / $0.75 | 128K | Reasoning 対応 |
> | @cf/mistralai/mistral-small-3.1-24b-instruct | $0.351 / $0.555 | 128K | Vision 対応 |
> | @cf/qwen/qwen3.8-27b | $0.45 / $3.20 | 記載なし | 中国語混入リスクは要検証 |
> | @cf/moonshotai/kimi-k2.6 | $0.95 / $4.00 | 262K | 有料プランが必要 |
>
> 所感:
>
> - 現行の Gemma 4 は、料金、コンテキスト長、機能のどれも候補より劣っておらず、今すぐ乗り換える理由は見当たりません。
> - 入力だけ安い glm-4.7-flash は、出力が Gemma 4 より高く($0.40 対 $0.30)、利点は小さいです。
> - 比較対象だった旧モデルの Llama 3.3 70B は $0.293 / $2.253 で、コンテキストも 24K でした。
> - どのページにも日本語品質の記載はありません。乗り換えるなら、実際の質問で試してから決めてください。
> - 廃止リスクが小さい順に選ぶなら、同じ Google 系で、changelog 上は 6 か月前に追加された Gemma 4 が現状では無難です。
>
> 注意: 上の内容は、サブエージェントが Cloudflare の各ページから集めたものです。gpt-oss-20b と qwen3.8-27b のコンテキスト長は、モデルページが未取得のため確認できていません。

</details>

## まとめ

Cloudflare Workers AIは、回答を生成するモデルの入れ替えが手軽です。モデルの入れ替えに必要だった変更は、モデル名、考える段階を止める1つのパラメータ、応答の取り出し方の3点でした。問いかけへの対策は別に加えましたが、検索の仕組みやデプロイの流れには手を入れていません。料金も、100万トークンあたり入力 $0.293、出力 $2.253だったLlama 3.3 70Bから、入力 $0.10、出力 $0.30のGemma 4に下がりました。
