# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = "law-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days

  tags = azurerm_resource_group.main.tags
}

# Application Insights
resource "azurerm_application_insights" "main" {
  name                = "appi-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  workspace_id        = azurerm_log_analytics_workspace.main.id
  application_type    = "web"

  tags = azurerm_resource_group.main.tags
}

# Monitor Action Group for Alerts
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  short_name          = "ag-${var.environment}"

  tags = azurerm_resource_group.main.tags
}

# Metric Alerts
resource "azurerm_monitor_metric_alert" "container_app_cpu" {
  name                = "alert-container-app-cpu-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_container_app.app.id]
  description         = "High CPU usage on Container App"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.App/containerApps"
    metric_name      = "CpuPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_monitor_metric_alert" "container_app_memory" {
  name                = "alert-container-app-memory-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_container_app.app.id]
  description         = "High memory usage on Container App"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.App/containerApps"
    metric_name      = "MemoryPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_monitor_metric_alert" "mysql_cpu" {
  name                = "alert-mysql-cpu-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_mysql_flexible_server.main.id]
  description         = "High CPU usage on MySQL server"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.DBforMySQL/flexibleServers"
    metric_name      = "cpu_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 75
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_monitor_metric_alert" "mysql_connections" {
  name                = "alert-mysql-connections-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_mysql_flexible_server.main.id]
  description         = "High connection count on MySQL server"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.DBforMySQL/flexibleServers"
    metric_name      = "active_connections"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_monitor_metric_alert" "storage_availability" {
  name                = "alert-storage-availability-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_storage_account.app_data.id]
  description         = "Storage account availability issue"
  severity            = 1
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Storage/storageAccounts"
    metric_name      = "Availability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 99
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = azurerm_resource_group.main.tags
}

# Log Analytics Queries and Alerts
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "error_rate" {
  name                = "alert-error-rate-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  evaluation_frequency = "PT5M"
  window_duration      = "PT15M"
  scopes               = [azurerm_log_analytics_workspace.main.id]
  severity             = 2

  criteria {
    query                   = <<-QUERY
      AppTraces
      | where TimeGenerated > ago(15m)
      | where SeverityLevel >= 3
      | summarize ErrorCount = count() by bin(TimeGenerated, 5m)
      | where ErrorCount > 10
    QUERY
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.main.id]
  }

  tags = azurerm_resource_group.main.tags
}

# Azure Dashboard
resource "azurerm_portal_dashboard" "main" {
  name                = "dashboard-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  dashboard_properties = jsonencode({
    lenses = {
      "0" = {
        order = 0
        parts = {
          "0" = {
            position = {
              x = 0
              y = 0
              rowSpan = 2
              colSpan = 3
            }
            metadata = {
              inputs = [
                {
                  name = "resourceId"
                  value = azurerm_container_app.app.id
                }
              ]
              type = "Extension/HubsExtension/PartType/ResourcePart"
            }
          }
          "1" = {
            position = {
              x = 3
              y = 0
              rowSpan = 2
              colSpan = 3
            }
            metadata = {
              inputs = [
                {
                  name = "resourceId"
                  value = azurerm_mysql_flexible_server.main.id
                }
              ]
              type = "Extension/HubsExtension/PartType/ResourcePart"
            }
          }
          "2" = {
            position = {
              x = 6
              y = 0
              rowSpan = 2
              colSpan = 3
            }
            metadata = {
              inputs = [
                {
                  name = "resourceId"
                  value = azurerm_storage_account.app_data.id
                }
              ]
              type = "Extension/HubsExtension/PartType/ResourcePart"
            }
          }
        }
      }
    }
    metadata = {
      model = {
        timeRange = {
          value = {
            relative = {
              duration = 24
              timeUnit = 1
            }
          }
          type = "MsPortalFx.Composition.Configuration.ValueTypes.TimeRange"
        }
      }
    }
  })

  tags = azurerm_resource_group.main.tags
}

# Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "container_app" {
  name                       = "diag-container-app-${var.project_name}-${var.environment}"
  target_resource_id         = azurerm_container_app.app.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "ContainerAppConsoleLogs"
  }

  enabled_log {
    category = "ContainerAppSystemLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

resource "azurerm_monitor_diagnostic_setting" "mysql" {
  name                       = "diag-mysql-${var.project_name}-${var.environment}"
  target_resource_id         = azurerm_mysql_flexible_server.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "MySqlSlowLogs"
  }

  enabled_log {
    category = "MySqlAuditLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

resource "azurerm_monitor_diagnostic_setting" "application_gateway" {
  name                       = "diag-agw-${var.project_name}-${var.environment}"
  target_resource_id         = azurerm_application_gateway.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  enabled_log {
    category = "ApplicationGatewayPerformanceLog"
  }

  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}