variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "file_share_backup_policy" {
  description = "    A map objects for backup and retation options.\n\n    - name - (Optional) The name of the private endpoint. One will be generated if not set.\n    - role_assignments - (Optional) A map of role assignments to create on the\n\n    - backup - (required) backup options.\n        - frequency - (Required) Sets the backup frequency. Possible values are hourly, Daily and Weekly.\n        - time - (required) Specify time in a 24 hour format HH:MM. \"22:00\"\n        - hour_interval - (Optional) Interval in hour at which backup is triggered. Possible values are 4, 6, 8 and 12. This is used when frequency is hourly. 6\n        - hour_duration -  (Optional) Duration of the backup window in hours. Possible values are between 4 and 24 This is used when frequency is hourly. 12\n        - weekdays -  (Optional) The days of the week to perform backups on. Must be one of Sunday, Monday, Tuesday, Wednesday, Thursday, Friday or Saturday. This is used when frequency is Weekly. [\"Tuesday\", \"Saturday\"]\n    - backup_tier - (Optional) The backup tier. Possible values are snapshot and vault-standard. Defaults to snapshot. When set to vault-standard, backups are stored in the Recovery Services vault. When set to snapshot, backups are stored as snapshots.\n    - snapshot_retention_in_days - (Optional) The number of days to retain snapshots when backup_tier is vault-standard. Must be less than retention_daily count. Defaults to 0.\n    - retention_daily - (Optional)\n      - count -\n    - retantion_weekly -\n      - count -\n      - weekdays -\n    - retantion_monthly -\n      - count -  # (Required) The number of monthly backups to keep. Must be between 1 and 9999\n      - weekdays - (Optional) The weekday backups to retain . Must be one of Sunday, Monday, Tuesday, Wednesday, Thursday, Friday or Saturday.\n      - weeks -  # (Optional) The weeks of the month to retain backups of. Must be one of First, Second, Third, Fourth, Last.\n      - days -  # (Optional) The days of the month to retain backups of. Must be between 1 and 31.\n      - include_last_days -  # (Optional) Including the last day of the month, default to false.\n    - retantion_yearly -\n      - months - # (Required) The months of the year to retain backups of. Must be one of January, February, March, April, May, June, July, August, September, October, November and December.\n      - count -  # (Required) The number of monthly backups to keep. Must be between 1 and 9999\n      - weekdays - (Optional) The weekday backups to retain . Must be one of Sunday, Monday, Tuesday, Wednesday, Thursday, Friday or Saturday.\n      - weeks -  # (Optional) The weeks of the month to retain backups of. Must be one of First, Second, Third, Fourth, Last.\n      - days -  # (Optional) The days of the month to retain backups of. Must be between 1 and 31.\n      - include_last_days -  # (Optional) Including the last day of the month, default to false.\n\n    example:\n      retentions = {\n      rest1 = {\n        backup = {\n          frequency     = \"hourly\"\n          time          = \"22:00\"\n          hour_interval = 6\n          hour_duration = 12\n          # weekdays      = [\"Tuesday\", \"Saturday\"]\n        }\n        retention_daily = 7\n        retention_weekly = {\n          count    = 7\n          weekdays = [\"Monday\", \"Wednesday\"]\n\n        }\n        retention_monthly = {\n          count = 5\n          # weekdays =  [\"Tuesday\",\"Saturday\"]\n          # weeks = [\"First\",\"Third\"]\n          days = [3, 10, 20]\n        }\n        retention_yearly = {\n          count  = 5\n          months = []\n          # weekdays =  [\"Tuesday\",\"Saturday\"]\n          # weeks = [\"First\",\"Third\"]\n          days = [3, 10, 20]\n        }\n\n        }\n      }\n"
  type = object({
    name     = string
    timezone = string

    frequency = string

    backup_tier                = optional(string, "snapshot")
    snapshot_retention_in_days = optional(number, 0)

    retention_daily = optional(number, null)

    backup = object({
      time = string
      hourly = optional(object({
        interval        = number
        start_time      = string
        window_duration = number
      }))
    })

    retention_weekly = optional(object({
      count    = optional(number, 7)
      weekdays = optional(list(string), [])
    }), {})

    retention_monthly = optional(object({
      count             = optional(number, 0)
      weekdays          = optional(list(string), [])
      weeks             = optional(list(string), [])
      days              = optional(list(number), [])
      include_last_days = optional(bool, false)
    }), {})

    retention_yearly = optional(object({
      count             = optional(number, 0)
      months            = optional(list(string), [])
      weekdays          = optional(list(string), [])
      weeks             = optional(list(string), [])
      days              = optional(list(number), [])
      include_last_days = optional(bool, false)
    }), {})
  })
  default = null
}

variable "ignore_body_changes" {
  description = "Body-relative paths to ignore for each AzAPI resource managed by this submodule. Paths use dot notation, for example properties.schedulePolicy.\nList indices are not supported; ignore the whole list property instead.\nThis argument is provider-private, so changes take effect only after apply, and ignored configuration is not sent to Azure until the path is removed.\n\n- recoveryservices_vaults_backup_policies - Body-relative paths ignored on the Microsoft.RecoveryServices/vaults/backupPolicies resource.\n"
  type = object({
    recoveryservices_vaults_backup_policies = optional(list(string), [])
  })
  default = {}
}

variable "location" {
  description = "The Azure region for this module's resources or telemetry deployment."
  type        = string
  default     = null
}

variable "recovery_vault_name" {
  description = "recovery_vault_name: specify a recovery_vault_name for the Azure Recovery Services Vault. Upper/Lower case letters, numbers and hyphens. number of characters 2-50"
  type        = string
  default     = ""
}

variable "resource_group_name" {
  description = "The resource group where the resources will be deployed."
  type        = string
  default     = ""
}

variable "resource_types" {
  description = "AzAPI resource types and API versions used by this submodule.\n\n- recoveryservices_vaults_backup_policies - Resource type and API version for the file share backup policy.\n"
  type = object({
    recoveryservices_vaults_backup_policies = optional(string, "Microsoft.RecoveryServices/vaults/backupPolicies@2024-10-01")
  })
  default = {}
}

variable "retry" {
  description = "Retry configuration applied to every azapi resource created by this module. Defaults to null (no custom retry).\n\n- error_message_regex  - (Optional) A list of regex patterns matching error messages that trigger a retry.\n- interval_seconds     - (Optional) Initial interval between retries in seconds.\n- max_interval_seconds - (Optional) Maximum interval between retries in seconds.\n\nSee <https://registry.terraform.io/providers/Azure/azapi/latest/docs/resources/resource#retry> for full semantics.\n"
  type = object({
    error_message_regex  = optional(list(string))
    interval_seconds     = optional(number)
    max_interval_seconds = optional(number)
  })
  default = null
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type        = map(string)
  default     = null
}

variable "timeouts" {
  description = "Default per-operation timeouts applied to every azapi resource created by this module. Defaults to null (provider defaults). Each value is a Go duration string (e.g. 30m, 1h).\n\n- create - (Optional) Timeout for create operations.\n- read   - (Optional) Timeout for read operations.\n- update - (Optional) Timeout for update operations.\n- delete - (Optional) Timeout for delete operations.\n"
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
