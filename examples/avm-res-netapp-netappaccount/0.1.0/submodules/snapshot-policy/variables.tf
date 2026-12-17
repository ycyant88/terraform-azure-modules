variable "account" {
  description = "  (Required) The Azure NetApp Files Account Resource ID, into which the Snapshot Policy will be created.\n\n  - resource_id - The Azure NetApp Files Account Resource ID.\n"
  type = object({
    resource_id = string
  })
  default = ""
}

variable "daily_schedule" {
  description = "  (Optional) The daily schedule for the snapshot policy.\n\n  - snapshots_to_keep - The number of snapshots to keep. Must be between 0 and 255.\n  - hour              - The hour of the day to take the snapshot. Must be between 0 and 23.\n  - minute            - The minute of the hour to take the snapshot. Must be between 0 and 59.\n  \n"
  type = object({
    snapshots_to_keep = number
    hour              = number
    minute            = number
  })
  default = null
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "enabled" {
  description = "(Required) Whether the snapshot policy is enabled. Defaults to true."
  type        = bool
  default     = true
}

variable "hourly_schedule" {
  description = "  (Optional) The hourly schedule for the snapshot policy.\n\n  - snapshots_to_keep - The number of snapshots to keep. Must be between 0 and 255.\n  - minute            - The minute of the hour to take the snapshot. Must be between 0 and 59.\n  \n"
  type = object({
    snapshots_to_keep = number
    minute            = number
  })
  default = null
}

variable "location" {
  description = "Azure region where the resource should be deployed."
  type        = string
  default     = ""
}

variable "monthly_schedule" {
  description = "  (Optional) The monthly schedule for the snapshot policy.\n\n  - snapshots_to_keep - The number of snapshots to keep. Must be between 0 and 255.\n  - days_of_month     - The list of days of the month (number) to take the snapshot. Values must be between 1 and 30.\n  - hour              - The hour of the day to take the snapshot. Must be between 0 and 23.\n  - minute            - The minute of the hour to take the snapshot. Must be between 0 and 59.\n  \n"
  type = object({
    snapshots_to_keep = number
    days_of_month     = set(number)
    hour              = number
    minute            = number
  })
  default = null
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

variable "weekly_schedule" {
  description = "  (Optional) The weekly schedule for the snapshot policy.\n\n  - snapshots_to_keep - The number of snapshots to keep. Must be between 0 and 255.\n  - day               - A list of the days of the week to take the snapshot. Must use the following in the list: Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday.\n  - hour              - The hour of the day to take the snapshot. Must be between 0 and 23.\n  - minute            - The minute of the hour to take the snapshot. Must be between 0 and 59.\n  \n"
  type = object({
    snapshots_to_keep = number
    day               = set(string)
    hour              = number
    minute            = number
  })
  default = null
}
