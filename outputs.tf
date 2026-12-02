output "agent_id" {
  value = subako_agent.deep_research.id
}

output "agent_version" {
  value = subako_agent.deep_research.version
}

output "vault_id" {
  value = one(subako_vault.exa[*].id)
}
