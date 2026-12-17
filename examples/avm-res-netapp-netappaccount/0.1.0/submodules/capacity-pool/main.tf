module "avm-res-netapp-netappaccount" {
  source           = "Azure/avm-res-netapp-netappaccount/azurerm"
  version          = "0.1.0"
  account          = var.account
  cool_access      = var.cool_access
  enable_telemetry = var.enable_telemetry
  encryption_type  = var.encryption_type
  location         = var.location
  name             = var.name
  qos_type         = var.qos_type
  service_level    = var.service_level
  size             = var.size
  tags             = var.tags
}
