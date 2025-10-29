output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.main.location
}

output "virtual_network_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "virtual_network_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = azurerm_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "IDs of the private application subnets"
  value       = azurerm_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  description = "IDs of the private database subnets"
  value       = azurerm_subnet.private_db[*].id
}

output "application_gateway_id" {
  description = "ID of the application gateway"
  value       = azurerm_application_gateway.main.id
}

output "application_gateway_public_ip" {
  description = "Public IP address of the application gateway"
  value       = azurerm_public_ip.agw.ip_address
}

output "application_gateway_fqdn" {
  description = "FQDN of the application gateway"
  value       = azurerm_public_ip.agw.fqdn
}

output "container_app_id" {
  description = "ID of the container app"
  value       = azurerm_container_app.app.id
}

output "container_app_fqdn" {
  description = "FQDN of the container app"
  value       = azurerm_container_app.app.latest_revision_fqdn
}

output "container_app_environment_id" {
  description = "ID of the container app environment"
  value       = azurerm_container_app_environment.main.id
}

output "mysql_server_id" {
  description = "ID of the MySQL flexible server"
  value       = azurerm_mysql_flexible_server.main.id
}

output "mysql_server_fqdn" {
  description = "FQDN of the MySQL flexible server"
  value       = azurerm_mysql_flexible_server.main.fqdn
  sensitive   = true
}

output "mysql_database_name" {
  description = "Name of the MySQL database"
  value       = azurerm_mysql_flexible_database.app.name
}

output "storage_account_app_data_id" {
  description = "ID of the application data storage account"
  value       = azurerm_storage_account.app_data.id
}

output "storage_account_app_data_name" {
  description = "Name of the application data storage account"
  value       = azurerm_storage_account.app_data.name
}

output "storage_account_logs_id" {
  description = "ID of the logs storage account"
  value       = azurerm_storage_account.logs.id
}

output "storage_account_logs_name" {
  description = "Name of the logs storage account"
  value       = azurerm_storage_account.logs.name
}

output "key_vault_id" {
  description = "ID of the key vault"
  value       = azurerm_key_vault.main.id
}

output "key_vault_uri" {
  description = "URI of the key vault"
  value       = azurerm_key_vault.main.vault_uri
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "application_insights_id" {
  description = "ID of Application Insights"
  value       = azurerm_application_insights.main.id
}

output "application_insights_connection_string" {
  description = "Connection string of Application Insights"
  value       = azurerm_application_insights.main.connection_string
  sensitive   = true
}

output "application_insights_instrumentation_key" {
  description = "Instrumentation key of Application Insights"
  value       = azurerm_application_insights.main.instrumentation_key
  sensitive   = true
}

output "user_assigned_identity_id" {
  description = "ID of the user assigned managed identity"
  value       = azurerm_user_assigned_identity.app.id
}

output "user_assigned_identity_principal_id" {
  description = "Principal ID of the user assigned managed identity"
  value       = azurerm_user_assigned_identity.app.principal_id
}

output "private_dns_zone_mysql_id" {
  description = "ID of the MySQL private DNS zone"
  value       = azurerm_private_dns_zone.mysql.id
}

output "waf_policy_id" {
  description = "ID of the WAF policy"
  value       = azurerm_web_application_firewall_policy.main.id
}

output "monitor_action_group_id" {
  description = "ID of the monitor action group"
  value       = azurerm_monitor_action_group.main.id
}

output "dashboard_url" {
  description = "URL of the Azure portal dashboard"
  value       = "https://portal.azure.com/#@${data.azurerm_client_config.current.tenant_id}/dashboard/arm${azurerm_portal_dashboard.main.id}"
}