output "name" {
  value       = module.avm-res-netapp-netappaccount.name
  description = "The name of the Azure NetApp Files Snapshot Policy."
}

output "resource_id" {
  value       = module.avm-res-netapp-netappaccount.resource_id
  description = "The Azure NetApp Files Snapshot Policy Resource ID."
}
