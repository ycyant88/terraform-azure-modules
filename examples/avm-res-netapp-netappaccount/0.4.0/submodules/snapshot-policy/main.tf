module "avm-res-netapp-netappaccount" {
  source           = "Azure/avm-res-netapp-netappaccount/azurerm"
  version          = "0.4.0"
  account          = var.account
  daily_schedule   = var.daily_schedule
  enable_telemetry = var.enable_telemetry
  enabled          = var.enabled
  hourly_schedule  = var.hourly_schedule
  location         = var.location
  monthly_schedule = var.monthly_schedule
  name             = var.name
  tags             = var.tags
  weekly_schedule  = var.weekly_schedule
}
