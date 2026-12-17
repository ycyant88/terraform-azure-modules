module "avm-res-netapp-netappaccount" {
  source                  = "Azure/avm-res-netapp-netappaccount/azurerm"
  version                 = "0.3.0"
  account                 = var.account
  daily_backups_to_keep   = var.daily_backups_to_keep
  enable_telemetry        = var.enable_telemetry
  enabled                 = var.enabled
  location                = var.location
  monthly_backups_to_keep = var.monthly_backups_to_keep
  name                    = var.name
  tags                    = var.tags
  weekly_backups_to_keep  = var.weekly_backups_to_keep
}
