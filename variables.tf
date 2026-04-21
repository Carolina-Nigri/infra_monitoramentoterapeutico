variable "location" {
  default = "East US 2"
}

variable "suffix" {
  description = "Sufixo opcional para nomes (ex: dev, prod)"
  type        = string
  default     = ""
}

variable "names" {
  type = object({
    resource_group   = string
    storage_account  = string
    app_service      = string
    static_web_app   = string
    app_insights     = string
    key_vault        = string
  })
}

variable "jwt_key" {
  description = "Chave JWT da aplicação"
  type        = string
  sensitive   = true
}