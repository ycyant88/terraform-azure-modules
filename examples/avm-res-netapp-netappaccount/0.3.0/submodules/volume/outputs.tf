output "name" {
  value       = module.avm-res-netapp-netappaccount.name
  description = "The name of the Azure Netapp Files Volume"
}

output "resource_id" {
  value       = module.avm-res-netapp-netappaccount.resource_id
  description = "The Resource ID of the Azure Netapp Files Volume"
}
