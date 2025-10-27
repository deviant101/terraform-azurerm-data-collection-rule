output "id" {
  description = "ID of the Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.dcr.id
}

output "name" {
  description = "Name of the Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.dcr.name
}

output "immutable_id" {
  description = "Immutable ID of the Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.dcr.immutable_id
}

output "location" {
  description = "Location of the Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.dcr.location
}

output "resource_group_name" {
  description = "Resource group name of the Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.dcr.resource_group_name
}

output "association_ids" {
  description = "Map of target resource IDs to their DCR association IDs"
  value       = { for a in azurerm_monitor_data_collection_rule_association.dcr_association : a.target_resource_id => a.id }
}
