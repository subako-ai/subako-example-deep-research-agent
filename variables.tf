variable "agent_name" {
  description = "The agent's name in the workspace."
  type        = string
  default     = "Deep Research"
}

variable "use_exa_api_key" {
  description = "Whether to create a vault holding an Exa API key (exa_api_key)."
  type        = bool
  default     = false
}

variable "exa_api_key" {
  description = "An Exa API key, used when use_exa_api_key is true. Never stored in the state."
  type        = string
  default     = null
  sensitive   = true
  ephemeral   = true
}
