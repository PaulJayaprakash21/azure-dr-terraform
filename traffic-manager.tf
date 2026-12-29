# The global layer has its own resource group, apart from both regions.
resource "azurerm_resource_group" "global" {
  name     = "rg-${var.name}-global"
  location = var.secondary_location
  tags     = var.tags
}

resource "azurerm_traffic_manager_profile" "this" {
  name                   = "tm-${local.unique}"
  resource_group_name    = azurerm_resource_group.global.name
  traffic_routing_method = "Priority"
  tags                   = var.tags

  dns_config {
    relative_name = local.unique
    ttl           = 30
  }

  # Three failed probes after the first one, 10 seconds apart.
  monitor_config {
    protocol                     = "HTTP"
    port                         = 80
    path                         = "/health"
    interval_in_seconds          = 10
    timeout_in_seconds           = 5
    tolerated_number_of_failures = 3
  }
}

resource "azurerm_traffic_manager_azure_endpoint" "primary" {
  name               = "primary"
  profile_id         = azurerm_traffic_manager_profile.this.id
  target_resource_id = module.primary.public_ip_id
  priority           = 1

  # The failover scripts switch this on and off.
  lifecycle {
    ignore_changes = [enabled]
  }
}

resource "azurerm_traffic_manager_azure_endpoint" "secondary" {
  name               = "secondary"
  profile_id         = azurerm_traffic_manager_profile.this.id
  target_resource_id = module.secondary.public_ip_id
  priority           = 2
}

# ---------- Alert when an endpoint goes down ----------
resource "azurerm_monitor_action_group" "email" {
  name                = "ag-${var.name}"
  resource_group_name = azurerm_resource_group.global.name
  short_name          = "dr-alerts"

  email_receiver {
    name          = "owner"
    email_address = var.alert_email
  }
}

resource "azurerm_monitor_metric_alert" "endpoint_down" {
  name                = "traffic-manager-endpoint-down"
  resource_group_name = azurerm_resource_group.global.name
  scopes              = [azurerm_traffic_manager_profile.this.id]
  description         = "Traffic Manager marked an endpoint as unhealthy."
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/trafficManagerProfiles"
    metric_name      = "ProbeAgentCurrentEndpointStateByProfileResourceId"
    aggregation      = "Minimum"
    operator         = "LessThan"
    threshold        = 1

    dimension {
      name     = "EndpointName"
      operator = "Include"
      values   = ["*"]
    }
  }

  action {
    action_group_id = azurerm_monitor_action_group.email.id
  }
}
