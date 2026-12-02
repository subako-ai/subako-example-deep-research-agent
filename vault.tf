# Optional: the Exa MCP server works without a key, with a rate-limited free
# tier. Set TF_VAR_exa_api_key to keep a key in a vault, and pass the vault
# when starting a session.

resource "subako_vault" "exa" {
  count        = var.use_exa_api_key ? 1 : 0
  display_name = "exa"
}

resource "subako_vault_credential" "exa" {
  count        = var.use_exa_api_key ? 1 : 0
  vault_id     = subako_vault.exa[0].id
  display_name = "Exa"

  mcp = {
    target = "https://mcp.exa.ai/mcp"
    auth   = { static_bearer = { token_wo = var.exa_api_key } }
  }

  # Bump to send a new key. The key itself never reaches the state.
  secrets_wo_version = 1
}
