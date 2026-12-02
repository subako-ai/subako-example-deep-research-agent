# Subako Terraform Example: Deep Research + PDF Report Agent

Web検索で調べ、出典付きのPDFレポートにまとめて返す [Subako](https://subako.ai) のエージェントを、[Subako の Terraform Provider](https://github.com/subako-ai/terraform-provider-subako) で定義する例です。

- 解説記事: [Agent as Code – Terraform で管理する Subako のエージェント](https://zenn.dev/kikuvi/articles/subako-agent-as-infrastructure)
- 同じエージェントをコンソールで作る記事: [15分でわかるSubako概要](https://zenn.dev/kikuvi/articles/subako-quickstart-with-console)

## 何ができるか

| Resource | 内容 |
| --- | --- |
| `subako_skill.deep_research` | 調査の手順書([`skills/deep-research/SKILL.md`](skills/deep-research/SKILL.md)) |
| `subako_function.web` | URLを開いて本文をMarkdownで返す Function ([ソース](https://github.com/subako-ai/subako-function-examples/tree/main/typescript/web)) |
| `subako_function.typst` | MarkdownからPDFを作る Function ([ソース](https://github.com/subako-ai/subako-function-examples/tree/main/rust/typst)) |
| `subako_agent.deep_research` | Sparrow + Exa の MCP サーバー + 上の Skill と Function、人への質問、添付ファイル |
| `subako_vault.exa` (任意) | Exa の API キーを入れる Vault |

## 必要なもの

- Terraform 1.11 以上
- [Subako CLI](https://github.com/subako-ai/subako-cli)

## 使い方

`functions/` には、[subako-function-examples](https://github.com/subako-ai/subako-function-examples) の `web`(`typescript/web`)と `typst`(`rust/typst`)をビルドしたパッケージを、展開した状態で置いています。

```sh
# 1. Subako にログインし、反映先の Workspace を選ぶ
subako login --org <Organizationのハンドル> --server https://api.jp.cloud.subako.ai
subako workspace use <Workspace名>

# 2. 反映する
terraform init
terraform apply
```

apply が終わると、Workspace に Agent「Deep Research」が公開されます。コンソールの「Session」→「新しいSession」で Agent に `Deep Research` を選び、たとえば次のように頼んでみてください。

```
MCP(Model Context Protocol)の最近の動向を調べて、レポートにまとめてください。
```

エージェントがフォームで調査の範囲を確認し、検索とページの読み込みを繰り返したあと、PDFを添付して返します。

### Workspace を選ぶ

Provider は、Subako CLI の認証情報と、`subako workspace use` で選んだ Workspace を使います。CLI の選択を変えずに別の Workspace に反映するには、`SUBAKO_WORKSPACE` 環境変数で指定します。

```sh
SUBAKO_WORKSPACE=<Workspace ID> terraform apply
```

CI などでは、CLI のログインの代わりに API キーを `SUBAKO_TOKEN` で渡します。API キーは自身の Workspace に紐づいています。

### US リージョンで使う

`main.tf` の `model_provider_id` は、日本リージョンで Subako が提供している Model Provider「Subako」の ID です。US リージョンで使う場合は、`subako login` の `--server` を省略し(既定が US リージョンです)、コンソールの Model Provider ページのメニューにある「Model Provider ID をコピー」か、`subako model-provider list` で ID を確認して、置き換えてください。

### Agent の名前を変える

コンソールで作った `Deep Research` と同じ Workspace で試す場合は、名前を変えておくと区別しやすくなります。

```sh
terraform apply -var 'agent_name=Deep Research (Terraform)'
```

### Exa の API キーを使う (任意)

Exa の MCP サーバーは API キーなしでも使えますが、無料枠には制限があります。API キーを Vault に入れるには、次のようにします。

```sh
export TF_VAR_use_exa_api_key=true
export TF_VAR_exa_api_key=<ExaのAPIキー>
terraform apply
```

キーは write-only の引数で送られるので、state ファイルには残りません。そのため、Vault を作ったあとは plan や apply のたびに `TF_VAR_exa_api_key` を渡してください。キーを入れ替えるときは、[`vault.tf`](vault.tf) の `secrets_wo_version` を1つ上げます。

Session を開始するときに、Vault に `exa` を指定すると、キーが使われます。

## 片付け

```sh
terraform destroy
```

Agent とそのバージョン、Skill、Function、Vault が削除されます。Agent を削除すると、その Agent の Session も削除されます。

## License

Licensed under either of [Apache License, Version 2.0](LICENSE-APACHE) or [MIT license](LICENSE-MIT) at your option.

### Third-party components

`functions/typst/` bundles the following third-party assets under their own licenses:

| Component | License |
| --- | --- |
| Inter (`assets/fonts/Inter-*.ttf`) | [SIL Open Font License 1.1](third_party/fonts/Inter-OFL.txt) |
| IBM Plex Mono (`assets/fonts/IBMPlexMono-*.ttf`) | [SIL Open Font License 1.1](third_party/fonts/IBMPlexMono-OFL.txt) |
| Noto Sans JP (`assets/fonts/NotoSansJP-*.otf`) | [SIL Open Font License 1.1](third_party/fonts/NotoSansJP-OFL.txt) |
| Playfair Display (`assets/fonts/PlayfairDisplay-*.ttf`) | [SIL Open Font License 1.1](third_party/fonts/PlayfairDisplay-OFL.txt) |
| cmarker (`assets/packages/preview/cmarker/`) | [MIT](functions/typst/assets/packages/preview/cmarker/0.1.10/LICENSE) |

The license texts live outside `functions/typst/` so that the package published to Subako stays unchanged.
