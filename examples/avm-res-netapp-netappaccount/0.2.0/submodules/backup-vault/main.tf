module "avm-res-netapp-netappaccount" {
  source           = "Azure/avm-res-netapp-netappaccount/azurerm"
  version          = "0.2.0"
  account          = var.account
  enable_telemetry = var.enable_telemetry
  location         = var.location
  name             = var.name
  tags             = var.tags
}
