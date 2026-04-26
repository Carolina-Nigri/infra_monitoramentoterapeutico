output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "storage_account_name" {
  value = azurerm_storage_account.storage.name
}

output "backend_url" {
  value = azurerm_windows_web_app.backend.default_hostname
}

output "app_insights_name" {
  value = azurerm_application_insights.appinsights.name
}

output "key_vault_name" {
  value = azurerm_key_vault.kv.name
}