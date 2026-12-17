variable "account" {
  description = "  (Required) The Azure NetApp Files Account Resource ID, into which the capacity pool will be created.\n\n  - resource_id - The Azure NetApp Files Account Resource ID.\n"
  type = object({
    resource_id = string
  })
  default = ""
}

variable "cool_access" {
  description = "(Optional) Specifies whether the volume is cool access enabled. Default is false."
  type        = bool
  default     = false
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "encryption_type" {
  description = "(Optional) Specifies the encryption type of the volume."
  type        = string
  default     = "Single"
}

variable "location" {
  description = "Azure region where the resource should be deployed."
  type        = string
  default     = ""
}

variable "name" {
  description = "(Required) The name of the capacity pool."
  type        = string
  default     = ""
}

variable "qos_type" {
  description = "(Optional) Specifies the QoS type of the volume."
  type        = string
  default     = "Auto"
}

variable "service_level" {
  description = "(Optional) The service level of the capacity pool. Defaults to 'Standard'."
  type        = string
  default     = "Standard"
}

variable "size" {
  description = "  (Required) The size of the capacity pool in bytes. Default is 4 TiB (4398046511104 bytes).\n  \n  You can only take advantage of the 1-TiB minimum if all the volumes in the capacity pool are using Standard network features. \"\n"
  type        = number
  default     = 4398046511104
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type        = map(string)
  default     = null
}
