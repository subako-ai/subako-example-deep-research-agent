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

# The model provider Subako runs, and Sparrow in it.
data "subako_model_providers" "all" {}

locals {
  subako_provider = one([for p in data.subako_model_providers.all.providers : p if p.type == "platform"])
  sparrow         = one([for m in local.subako_provider.models : m.model if m.display_name == "Sparrow"])
}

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
  name              = var.agent_name
  model_provider_id = local.subako_provider.id
  system_prompt     = "あなたはリサーチアシスタントです。調査やレポートを頼まれたら、まず deep-research スキルを読み、その手順に従ってください。"

  model = {
    openai_responses = {
      name             = local.sparrow
      max_tokens       = 64000
      context_window   = 400000
      reasoning_effort = "high"
    }
  }

  mcp_servers = [{
    name           = "exa"
    url            = "https://mcp.exa.ai/mcp"
    default_policy = "allow"
  }]

  skills = [{
    name     = "deep-research"
    skill_id = subako_skill.deep_research.id
  }]

  functions = [
    {
      name           = "web"
      source         = { workspace = { function_id = subako_function.web.id } }
      default_policy = "allow"
      timeout_secs   = 120
      network        = { unrestricted = {} }
    },
    {
      name           = "typst"
      source         = { workspace = { function_id = subako_function.typst.id } }
      default_policy = "allow"
      timeout_secs   = 120
      network        = { none = {} }
    },
  ]

  attachments = "enabled"

  builtin = {
    ask_user = { widgets = [{ select = {} }, { text = {} }, { confirm = {} }] }
  }
}
