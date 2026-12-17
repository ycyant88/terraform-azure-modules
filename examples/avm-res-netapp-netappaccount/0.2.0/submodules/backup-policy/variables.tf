variable "account" {
  description = "  (Required) The Azure NetApp Files Account Resource ID, into which the Backup Policy will be created.\n\n  - resource_id - The Azure NetApp Files Account Resource ID.\n"
  type = object({
    resource_id = string
  })
  default = ""
}

variable "daily_backups_to_keep" {
  description = "(Required) The number of daily backups to keep. Defaults to 2."
  type        = number
  default     = 2
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "enabled" {
  description = "(Required) Whether the backup policy is enabled. Defaults to true."
  type        = bool
  default     = true
}

variable "location" {
  description = "Azure region where the resource should be deployed."
  type        = string
  default     = ""
}

variable "monthly_backups_to_keep" {
  description = "(Required) The number of monthly backups to keep. Defaults to 1."
  type        = number
  default     = 1
}

variable "name" {
  description = "(Required) The name of the backup policy."
  type        = string
  default     = ""
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type        = map(string)
  default     = null
}

variable "weekly_backups_to_keep" {
  description = "(Required) The number of weekly backups to keep. Defaults to 1."
  type        = number
  default     = 1
}
