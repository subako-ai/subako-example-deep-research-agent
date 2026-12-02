# Subako Terraform Example: Deep Research + PDF Report Agent

A [Subako](https://subako.ai) agent that researches a topic on the web and returns a PDF report with citations, defined with the [Subako Terraform Provider](https://github.com/subako-ai/terraform-provider-subako).

- Walkthrough (Japanese): [Agent as Code – Terraform で管理する Subako のエージェント](https://zenn.dev/kikuvi/articles/subako-agent-as-infrastructure)
- Building the same agent in the console (Japanese): [15分でわかるSubako概要](https://zenn.dev/kikuvi/articles/subako-quickstart-with-console)

## What's inside

| Resource | What it is |
| --- | --- |
| `subako_skill.deep_research` | The research procedure ([`skills/deep-research/SKILL.md`](skills/deep-research/SKILL.md)) |
| `subako_function.web` | A Function that opens a URL and returns the page as Markdown ([source](https://github.com/subako-ai/subako-function-examples/tree/main/typescript/web)) |
| `subako_function.typst` | A Function that renders Markdown to PDF ([source](https://github.com/subako-ai/subako-function-examples/tree/main/rust/typst)) |
| `subako_agent.deep_research` | Sparrow + the Exa MCP server + the Skill and Functions above, with ask-user forms and attachments |
| `subako_vault.exa` (optional) | A Vault holding your Exa API key |

## Requirements

- Terraform 1.11 or later
- [Subako CLI](https://github.com/subako-ai/subako-cli)

## Usage

`functions/` holds the built `web` (`typescript/web`) and `typst` (`rust/typst`) packages from [subako-function-examples](https://github.com/subako-ai/subako-function-examples), already unpacked.

```sh
# 1. Sign in to Subako and pick the Workspace to deploy to
subako login --org <organization handle> --server https://api.jp.cloud.subako.ai
subako workspace use <workspace name>

# 2. Deploy
terraform init
terraform apply
```

When the apply finishes, the Agent "Deep Research" is published in the Workspace. Start a new Session in the console with the `Deep Research` Agent and ask, for example:

```
Research recent developments in MCP (Model Context Protocol) and summarize them in a report.
```

The agent confirms the scope of the research with a form, searches and reads pages, and replies with a PDF attached.

### Choosing the Workspace

The provider uses the Subako CLI's credentials and the Workspace selected with `subako workspace use`. To deploy to another Workspace without changing the CLI's selection, set `SUBAKO_WORKSPACE`:

```sh
SUBAKO_WORKSPACE=<workspace ID> terraform apply
```

In CI, pass an API key in `SUBAKO_TOKEN` instead of signing in with the CLI. An API key belongs to its own Workspace.

### Using the US region

`model_provider_id` in `main.tf` is the ID of the "Subako" Model Provider in the Japan region. To use the US region, leave out `--server` in `subako login` (the US region is the default), then look up the ID with "Copy Model Provider ID" in the menu on the console's Model Providers page, or with `subako model-provider list`, and replace it.

### Renaming the Agent

If you try this in the same Workspace as a `Deep Research` Agent you built in the console, give this one another name to tell them apart:

```sh
terraform apply -var 'agent_name=Deep Research (Terraform)'
```

### Using an Exa API key (optional)

The Exa MCP server works without an API key, but the free tier is rate limited. To put your API key in a Vault:

```sh
export TF_VAR_use_exa_api_key=true
export TF_VAR_exa_api_key=<your Exa API key>
terraform apply
```

The key is sent through a write-only argument, so it never lands in the state file. That also means you must pass `TF_VAR_exa_api_key` on every plan and apply once the Vault exists. To rotate the key, bump `secrets_wo_version` in [`vault.tf`](vault.tf) by one.

Select the `exa` Vault when you start a Session to use the key.

## Cleaning up

```sh
terraform destroy
```

This deletes the Agent and its versions, the Skill, the Functions, and the Vault. Deleting the Agent also deletes its Sessions.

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
