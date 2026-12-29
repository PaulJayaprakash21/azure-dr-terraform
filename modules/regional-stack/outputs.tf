output "resource_group_name" { value = azurerm_resource_group.this.name }
output "public_ip_id" { value = azurerm_public_ip.this.id }
output "fqdn" { value = azurerm_public_ip.this.fqdn }
output "vmss_name" { value = azurerm_linux_virtual_machine_scale_set.web.name }
