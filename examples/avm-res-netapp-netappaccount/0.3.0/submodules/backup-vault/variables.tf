variable "account" {
  description = "  (Required) The Azure NetApp Files Account Resource ID, into which the Backup Vault will be created.\n\n  - resource_id - The Azure NetApp Files Account Resource ID.\n"
  type = object({
    resource_id = string
  })
  default = ""
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "location" {
  description = "Azure region where the resource should be deployed."
  type        = string
  default     = ""
}

variable "name" {
  description = "(Required) The name of the backup vault."
  type        = string
  default     = ""
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type        = map(string)
  default     = null
}
