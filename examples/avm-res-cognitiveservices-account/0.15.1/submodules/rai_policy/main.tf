module "avm-res-cognitiveservices-account" {
  source              = "Azure/avm-res-cognitiveservices-account/azurerm"
  version             = "0.15.1"
  base_policy_name    = var.base_policy_name
  content_filters     = var.content_filters
  custom_block_lists  = var.custom_block_lists
  enable_telemetry    = var.enable_telemetry
  ignore_body_changes = var.ignore_body_changes
  location            = var.location
  mode                = var.mode
  name                = var.name
  parent_id           = var.parent_id
  resource_types      = var.resource_types
  retry               = var.retry
  tags                = var.tags
  timeouts            = var.timeouts
}
