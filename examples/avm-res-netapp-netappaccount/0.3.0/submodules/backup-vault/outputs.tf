output "name" {
  value       = module.avm-res-netapp-netappaccount.name
  description = "The name of the Azure NetApp Files Backup Vault."
}

output "resource_id" {
  value       = module.avm-res-netapp-netappaccount.resource_id
  description = "The Azure NetApp Files Backup Vault Resource ID."
}
