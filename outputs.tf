output "app_url" {
  description = "Use this address. It follows whichever region is active."
  value       = "http://${azurerm_traffic_manager_profile.this.fqdn}"
}

output "primary_url" { value = "http://${module.primary.fqdn}" }
output "secondary_url" { value = "http://${module.secondary.fqdn}" }
output "global_resource_group" { value = azurerm_resource_group.global.name }
output "traffic_manager_name" { value = azurerm_traffic_manager_profile.this.name }
output "primary_resource_group" { value = module.primary.resource_group_name }
output "primary_vmss_name" { value = module.primary.vmss_name }
output "secondary_resource_group" { value = module.secondary.resource_group_name }
output "secondary_vmss_name" { value = module.secondary.vmss_name }
