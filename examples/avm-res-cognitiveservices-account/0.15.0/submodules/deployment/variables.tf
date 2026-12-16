variable "dynamic_throttling_enabled" {
  description = "(Optional) Whether dynamic throttling is enabled. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "ignore_body_changes" {
  description = "Body-relative dot paths in cognitiveservices_accounts_deployments to ignore. Ignored configuration is not sent to Azure. Changes take effect only after apply."
  type = object({
    cognitiveservices_accounts_deployments = optional(list(string), [])
  })
  default = {}
}

variable "location" {
  description = "The Azure region for this module's resources or telemetry deployment."
  type        = string
  default     = null
}

variable "lock_id" {
  description = "(Optional) Resource ID used as a mutex to serialize deployment operations. When set, the parent Cognitive Services Account ID is typically used so AzAPI serializes create/update operations across sibling deployments."
  type        = string
  default     = null
}

variable "model" {
  description = "- format  - (Required) The format of the Cognitive Services Account Deployment model. Common values are OpenAI and Anthropic.\n- name    - (Required) The name of the Cognitive Services Account Deployment model.\n- version - (Optional) The version of Cognitive Services Account Deployment model.\n"
  type = object({
    format  = string
    name    = string
    version = optional(string)
  })
  default = ""
}

variable "model_provider_data" {
  description = "(Optional) Model-provider attestation data required for supported partner-model deployments (for example, Anthropic Claude). Defaults to null, in which case modelProviderData is omitted from the deployment request. Not required for first-party OpenAI deployments.\n\n - organization_name - (Required) The name of the organization accepting the partner model's terms.\n - country_code      - (Required) Two-letter country or region code of the organization.\n - industry          - (Required) Industry accepted by the provider. Use a lowercase value for Anthropic.\n\nFor Anthropic Claude, submitting these values can accept [Marketplace terms](https://learn.microsoft.com/azure/developer/ai/how-to/deploy-claude-foundry#terms-of-use) and incur charges. Only supply accurate values when authorized. These values are stored in Terraform state.\n"
  type = object({
    organization_name = string
    country_code      = string
    industry          = string
  })
  default = null
}

variable "name" {
  description = "(Required) The name of the Cognitive Services Account Deployment. Changing this forces a new resource to be created."
  type        = string
  default     = ""
}

variable "parent_id" {
  description = "(Required) The resource ID of the parent Cognitive Services Account that owns this deployment."
  type        = string
  default     = ""
}

variable "rai_policy_name" {
  description = "(Optional) The name of the RAI policy associated with the deployment."
  type        = string
  default     = null
}

variable "resource_types" {
  description = "Override cognitiveservices_accounts_deployments to select the ARM type and API version for deployments."
  type = object({
    cognitiveservices_accounts_deployments = optional(string, "Microsoft.CognitiveServices/accounts/deployments@2026-05-01")
  })
  default = {}
}

variable "retry" {
  description = "Retry configuration applied to the azapi_resource managed by this submodule. Defaults to null (no custom retry).\n\n- error_message_regex  - (Optional) A list of regex patterns matching error messages that trigger a retry.\n- interval_seconds     - (Optional) Initial interval between retries in seconds.\n- max_interval_seconds - (Optional) Maximum interval between retries in seconds.\n\nSee <https://registry.terraform.io/providers/Azure/azapi/latest/docs/resources/resource#retry> for full semantics.\n"
  type = object({
    error_message_regex  = optional(list(string))
    interval_seconds     = optional(number)
    max_interval_seconds = optional(number)
  })
  default = null
}

variable "scale" {
  description = "- type     - (Required) The name of the SKU.\n- capacity - (Optional) Tokens-per-Minute (TPM). Defaults to 1.\n- family   - (Optional) Hardware generation, for the same SKU.\n- size     - (Optional) The SKU size.\n- tier     - (Optional) Possible values are Free, Basic, Standard, Premium, Enterprise.\n"
  type = object({
    capacity = optional(number, 1)
    family   = optional(string)
    size     = optional(string)
    tier     = optional(string)
    type     = string
  })
  default = ""
}

variable "spillover_deployment_name" {
  description = "Name of an existing compatible deployment to receive traffic when this deployment reaches its throughput limit. Provision the target first."
  type        = string
  default     = null
}

variable "tags" {
  description = "(Optional) A mapping of tags to assign to the deployment. Omitted or null tags retain provider defaults; account tags are not inherited."
  type        = map(string)
  default     = null
}

variable "timeouts" {
  description = "Per-operation timeouts for the deployment resource. Defaults to null (provider defaults). Each value is a Go duration string (e.g. 30m, 1h).\n"
  type = object({
    create = optional(string)
    delete = optional(string)
    read   = optional(string)
    update = optional(string)
  })
  default = null
}

variable "version_upgrade_option" {
  description = "(Optional) Deployment model version upgrade option. Possible values are OnceNewDefaultVersionAvailable, OnceCurrentVersionExpired, and NoAutoUpgrade. Defaults to OnceNewDefaultVersionAvailable."
  type        = string
  default     = "OnceNewDefaultVersionAvailable"
}
