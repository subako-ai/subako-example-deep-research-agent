terraform {
  # Write-only arguments (used for the Exa API key) need Terraform 1.11.
  required_version = ">= 1.11"

  required_providers {
    subako = {
      source  = "subako-ai/subako"
      version = "~> 0.2.11"
    }
  }
}

# Uses the Subako CLI's credential and the workspace `subako workspace use`
# selected. Set SUBAKO_WORKSPACE (or workspace_id here) to pin another one, and
# SUBAKO_TOKEN to use an API key instead, as in CI.
provider "subako" {}

resource "subako_skill" "deep_research" {
  source_dir = "${path.module}/skills/deep-research"
}

# Run ./scripts/fetch-functions.sh first: it downloads the built packages and
# unpacks each into its directory.
resource "subako_function" "web" {
  source_dir = "${path.module}/functions/web"
}

resource "subako_function" "typst" {
  source_dir = "${path.module}/functions/typst"
}

resource "subako_agent" "deep_research" {
  # 名前、モデルと指示
  name              = var.agent_name
  model_provider_id = "01a17bc6-1f73-7460-92fd-dc9b270f1e4e" # Subako (日本リージョン)
  system_prompt     = "あなたはリサーチアシスタントです。調査やレポートを頼まれたら、まず deep-research スキルを読み、その手順に従ってください。"

  model = {
    openai_responses = {
      name             = "sparrow"
      max_tokens       = 64000
      context_window   = 400000
      reasoning_effort = "high"
    }
  }

  # MCPサーバー
  mcp_servers = [{
    name           = "exa"
    url            = "https://mcp.exa.ai/mcp"
    default_policy = "allow"
  }]

  # Skill
  skills = [{
    name     = "deep-research"
    skill_id = subako_skill.deep_research.id
  }]

  # Function
  functions = [
    {
      name           = "web"
      source         = { workspace = { function_id = subako_function.web.id } }
      default_policy = "allow"
      timeout_secs   = 120
      network        = { unrestricted = {} } # すべての公開Host
    },
    {
      name           = "typst"
      source         = { workspace = { function_id = subako_function.typst.id } }
      default_policy = "allow"
      timeout_secs   = 120
      network        = { none = {} } # ネットワークなし
    },
  ]

  # 添付ファイルと、人への質問
  attachments = "enabled"

  builtin = {
    ask_user = { widgets = [{ select = {} }, { text = {} }, { confirm = {} }] }
  }
}
