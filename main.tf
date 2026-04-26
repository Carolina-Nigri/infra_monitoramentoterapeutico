provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

data "azurerm_client_config" "current" {}

# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.names.resource_group
  location = var.location
}

# Storage Account
resource "azurerm_storage_account" "storage" {
  name                     = "${var.names.storage_account}${var.suffix}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

## Tabelas
resource "azurerm_storage_table" "categoria" {
  name                 = "CategoriaEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "cuidador_paciente" {
  name                 = "CuidadorPacienteEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "habilidade_avaliada" {
  name                 = "HabilidadeAvaliadaEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "habilidade" {
  name                 = "HabilidadeEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "meta_terapeutica" {
  name                 = "MetaTerapeuticaEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "metrica_desempenho" {
  name                 = "MetricaDesempenhoEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "nivel_dificuldade" {
  name                 = "NivelDificuldadeEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "observacao_familiar" {
  name                 = "ObservacaoFamiliarEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "organizacao_cliente" {
  name                 = "OrganizacaoClienteEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "paciente" {
  name                 = "PacienteEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "protocolo_intervencao" {
  name                 = "ProtocoloIntervencaoEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "sessao_interativa" {
  name                 = "SessaoInterativaEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

resource "azurerm_storage_table" "usuario" {
  name                 = "UsuarioEntity"
  storage_account_name = azurerm_storage_account.storage.name
}

# App Service Plan (Windows)
resource "azurerm_service_plan" "plan" {
  name                = "${var.names.app_service}-plan"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Windows"
  sku_name            = "B1"
}

# Application Insights
resource "azurerm_application_insights" "appinsights" {
  name                = var.names.app_insights
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  application_type    = "web"
}

# Backend (App Service - Windows)
resource "azurerm_windows_web_app" "backend" {
  name                = var.names.app_service
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan.id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    cors {
      allowed_origins = [
        "https://${azurerm_static_web_app.frontend.default_host_name}"
      ]
    }
  }

  app_settings = {
    "APP_CONFIG" = jsonencode({
      AppConfiguration = {
        AppInsightsConnectionString = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.appinsights_conn.id})"
        AzureTableStorageConnectionString = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.storage_conn.id})"
        JwtKey = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.jwt.id})"
        FrontEndUrl = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.frontend_url.id})"
      }
    })
  }

  depends_on = [
    azurerm_key_vault_secret.appinsights_conn,
    azurerm_key_vault_secret.storage_conn,
    azurerm_key_vault_secret.jwt,
    azurerm_key_vault_secret.frontend_url
  ]
}

# Key Vault
resource "azurerm_key_vault" "kv" {
  name                        = var.names.key_vault
  location                    = azurerm_resource_group.rg.location
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  purge_protection_enabled    = false
}

# Permissão Key Vault
resource "azurerm_key_vault_access_policy" "policy" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = ["Get", "Set", "List"]
}

resource "azurerm_key_vault_access_policy" "backend_policy" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_windows_web_app.backend.identity[0].principal_id

  secret_permissions = ["Get", "List"]
}

# Segredos Key Vault
## AppInsights Connection String
resource "azurerm_key_vault_secret" "appinsights_conn" {
  name         = "AppConfiguration--AppInsightsConnectionString"
  value        = azurerm_application_insights.appinsights.connection_string
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_key_vault_access_policy.policy
  ]
}

## Storage Connection String
resource "azurerm_key_vault_secret" "storage_conn" {
  name         = "AppConfiguration--AzureTableStorageConnectionString"
  value        = azurerm_storage_account.storage.primary_connection_string
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_key_vault_access_policy.policy
  ]
}

## JWT Key (manual)
resource "azurerm_key_vault_secret" "jwt" {
  name         = "AppConfiguration--JwtKey"
  value        = var.jwt_key
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_key_vault_access_policy.policy
  ]
}

# Frontend (Static App)
resource "azurerm_static_web_app" "frontend" {
  name                = var.names.static_web_app
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  sku_tier = "Free"
  sku_size = "Free"
}

## Frontend URL
resource "azurerm_key_vault_secret" "frontend_url" {
  name         = "AppConfiguration--FrontEndUrl"
  value        = "https://${azurerm_static_web_app.frontend.default_host_name}"
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_key_vault_access_policy.policy
  ]
}
