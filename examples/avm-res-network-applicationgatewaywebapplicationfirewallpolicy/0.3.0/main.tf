module "avm-res-network-applicationgatewaywebapplicationfirewallpolicy" {
  source              = "Azure/avm-res-network-applicationgatewaywebapplicationfirewallpolicy/azurerm"
  version             = "0.3.0"
  custom_rules        = var.custom_rules
  enable_telemetry    = var.enable_telemetry
  location            = var.location
  lock                = var.lock
  managed_rules       = var.managed_rules
  name                = var.name
  policy_settings     = var.policy_settings
  resource_group_name = var.resource_group_name
  role_assignments    = var.role_assignments
  tags                = var.tags
  timeouts            = var.timeouts
}
