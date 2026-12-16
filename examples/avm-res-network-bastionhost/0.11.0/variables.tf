variable "copy_paste_enabled" {
  description = "Specifies whether copy-paste functionality is enabled for the Azure Bastion Host."
  type = bool
  default = true
}

variable "diagnostic_settings" {
  description = "A map of diagnostic settings to create on the Key Vault. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.\n- name - (Optional) The name of the diagnostic setting. One will be generated if not set, however this will not be unique if you want to create multiple diagnostic setting resources.\n- log_categories - (Optional) A set of log categories to send to the log analytics workspace. Defaults to [].\n- log_groups - (Optional) A set of log groups to send to the log analytics workspace. Defaults to [\"allLogs\"].\n- metric_categories - (Optional) A set of metric categories to send to the log analytics workspace. Defaults to [\"AllMetrics\"].\n- log_analytics_destination_type - (Optional) The destination type for the diagnostic setting. Possible values are Dedicated and AzureDiagnostics. Defaults to Dedicated.\n- workspace_resource_id - (Optional) The resource ID of the log analytics workspace to send logs and metrics to.\n- storage_account_resource_id - (Optional) The resource ID of the storage account to send logs and metrics to.\n- event_hub_authorization_rule_resource_id - (Optional) The resource ID of the event hub authorization rule to send logs and metrics to.\n- event_hub_name - (Optional) The name of the event hub. If none is specified, the default event hub will be selected.\n- marketplace_partner_resource_id - (Optional) The full ARM resource ID of the Marketplace resource to which you would like to send Diagnostic LogsLogs.\n\nExample usage:\nhcl\n\ndiagnostic_settings = {\n  setting1 = {\n    log_analytics_destination_type = \"Dedicated\"\n    workspace_resource_id = \"logAnalyticsWorkspaceResourceId\"\n  }\n}\n\n\n> \u26a0\ufe0f log_analytics_destination_type IS SENT AGAIN AS OF THIS RELEASE. v0.6.0 passed it to azurerm_monitor_diagnostic_setting; v0.7.0 dropped the argument while keeping the variable, so between v0.7.0 and v0.9.0 the documented default Dedicated was silently discarded and ARM applied its own default. Composing the interface through Azure/avm-utl-interfaces/azure restores the v0.6.0 behaviour. A deployment created on v0.7.0-v0.9.0 with a Log Analytics destination will therefore show ONE in-place update to properties.logAnalyticsDestinationType on first plan after upgrading. That is a bug fix, not a regression, and it is an update rather than a replacement.\n"
  type = map(object({
    name                                     = optional(string, null)
    log_categories                           = optional(set(string), [])
    log_groups                               = optional(set(string), ["allLogs"])
    metric_categories                        = optional(set(string), ["AllMetrics"])
    log_analytics_destination_type           = optional(string, "Dedicated")
    workspace_resource_id                    = optional(string, null)
    storage_account_resource_id              = optional(string, null)
    event_hub_authorization_rule_resource_id = optional(string, null)
    event_hub_name                           = optional(string, null)
    marketplace_partner_resource_id          = optional(string, null)
  }))
  default = {}
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type = bool
  default = true
}

variable "file_copy_enabled" {
  description = "Specifies whether file copy functionality is enabled for the Azure Bastion Host."
  type = bool
  default = false
}

variable "ignore_body_changes" {
  description = "(Optional) Body property paths whose changes the azapi provider ignores after creation, letting an out-of-band controller own those properties without producing perpetual terraform plan drift.\n\n- authorization_locks - (Optional) Ignored body paths for the management locks on the Bastion host and its module-created public IP, for example [\"properties.notes\"]. Default [].\n- authorization_role_assignments - (Optional) Ignored body paths for the role assignments, for example [\"properties.description\"]. Default [].\n- insights_diagnostic_settings - (Optional) Ignored body paths for the Bastion host diagnostic settings, for example [\"properties.logs\"]. Default [].\n- network_bastion_hosts - (Optional) Ignored body paths for the Bastion host itself, for example [\"properties.scaleUnits\"]. Default []. Applies to BOTH Bastion writers -- the Developer SKU is a separate azapi_resource of the same ARM type and only one of the two exists for any given sku.\n- public_ip_address - (Optional) Child-scoped paths passed unchanged to the module-created public IP. This slot uses the module call's name to remain separate from the supplied-IP READ type setting.\n- public_ip_address.network_public_ip_addresses - Ignored paths for the child's public IP create writer. Default []. The pinned child does not support ignore_body_changes on its day-2 merge writer.\n- public_ip_address.authorization_locks - Ignored paths for locks owned by the child. Default [].\n- public_ip_address.authorization_role_assignments - Ignored paths for role assignments owned by the child. Default [].\n- public_ip_address.insights_diagnostic_settings - Ignored paths for diagnostic settings owned by the child. Default [].\n\nThe Bastion module's public-IP lock and role assignments remain parent-owned and use the top-level authorization_locks and authorization_role_assignments lists, not the child slot.\n\nPaths are body-relative dot notation and cannot target list indices. While a path is ignored, configuration changes at that path are no longer sent to Azure. The value is write-only provider state, so a change only takes effect after an apply, and supplying a non-empty list requires Terraform 1.11 or later.\n\n> Note: empty lists are collapsed to null before reaching the resource, because azapi_resource treats [] and null differently and only null means \"ignore nothing\".\n"
  type = object({
    authorization_locks            = optional(list(string), [])
    authorization_role_assignments = optional(list(string), [])
    insights_diagnostic_settings   = optional(list(string), [])
    network_bastion_hosts          = optional(list(string), [])
    public_ip_address = optional(object({
      network_public_ip_addresses    = optional(list(string), [])
      authorization_locks            = optional(list(string), [])
      authorization_role_assignments = optional(list(string), [])
      insights_diagnostic_settings   = optional(list(string), [])
    }), {})
  })
  default = {}
}

variable "ip_configuration" {
  description = "The IP configuration for the Azure Bastion Host.\n- name - The name of the IP configuration.\n- subnet_id - The ID of the subnet where the Azure Bastion Host will be deployed.\n- create_public_ip - Specifies whether a public IP address should be created by the module. \n- public_ip_tags - A map of tags to apply to the public IP address.\n- public_ip_merge_with_module_tags - If set to true, the public IP tags will be merged with the module's tags. If set to false, only the public_ip_tags will be applied to the public IP address.\n- public_ip_address_name - The Name of the public IP address to create. Will be ignored if public_ip_address_id is set.\n- public_ip_address_id - The ID of the public IP address associated with the Azure Bastion Host. If Set, create_public_ip must be set to false.\n"
  type = object({
    name                             = optional(string)
    subnet_id                        = string
    create_public_ip                 = optional(bool, true)
    public_ip_tags                   = optional(map(string), null)
    public_ip_merge_with_module_tags = optional(bool, true)
    public_ip_address_name           = optional(string, null)
    public_ip_address_id             = optional(string, null)
  })
  default = null
}

variable "ip_connect_enabled" {
  description = "Specifies whether IP connect functionality is enabled for the Azure Bastion Host."
  type = bool
  default = false
}

variable "kerberos_enabled" {
  description = "Specifies whether Kerberos authentication is enabled for the Azure Bastion Host."
  type = bool
  default = false
}

variable "location" {
  description = "The location of the Azure Bastion Host and related resources."
  type = string
  default = ""
}

variable "lock" {
  description = "Controls the Resource Lock configuration for this resource. The following properties can be specified:\n\n- kind - (Required) The type of lock. Possible values are \\\"CanNotDelete\\\" and \\\"ReadOnly\\\".\n- name - (Optional) The name of the lock. If not specified, a name will be generated based on the kind value. Changing this forces the creation of a new resource.\n- notes - (Optional) The notes recorded on the lock. If not specified, the AzureRM-era default for the kind is used -- \\\"Cannot delete the resource or its child resources.\\\" for CanNotDelete, \\\"Cannot delete or modify the resource or its child resources.\\\" for ReadOnly -- so an existing lock keeps the notes it already had.\n"
  type = object({
    kind  = string
    name  = optional(string, null)
    notes = optional(string, null)
  })
  default = null
}

variable "name" {
  description = "The name of the Azure Bastion Host."
  type = string
  default = ""
}

variable "parent_id" {
  description = "The ID of the resource group where the Azure Bastion Host will be deployed."
  type = string
  default = ""
}

variable "private_only_enabled" {
  description = "Specifies whether the Azure Bastion Host is configured to be private only. This is a premium SKU feature."
  type = bool
  default = false
}

variable "resource_types" {
  description = "(Optional) The Azure resource type and API version used for each resource this module reads or writes.\n\n- authorization_locks - (Optional) The type and API version of the management locks. Default Microsoft.Authorization/locks@2020-05-01, which is the value Azure/avm-utl-interfaces/azure 0.6.0 emits from lock_azapi.type.\n- authorization_role_assignments - (Optional) The type and API version of the role assignments. Default Microsoft.Authorization/roleAssignments@2022-04-01, which is the value Azure/avm-utl-interfaces/azure 0.6.0 emits.\n- insights_diagnostic_settings - (Optional) The type and API version of the diagnostic settings. Default Microsoft.Insights/diagnosticSettings@2021-05-01-preview, which is both the value Azure/avm-utl-interfaces/azure 0.6.0 emits and the version hashicorp/azurerm v4.81.0 used.\n- network_bastion_hosts - (Optional) The type and API version of the Bastion host. Default Microsoft.Network/bastionHosts@2024-05-01, carried forward unchanged from this module's v0.9.0 so that an upgrade is not silently also an API-version bump. Applies to BOTH Bastion writers.\n- network_public_ip_addresses - (Optional) The type and API version used to READ an existing public IP supplied through ip_configuration.public_ip_address_id. Nothing is written at this type; the module-created public IP is owned by Azure/avm-res-network-publicipaddress/azurerm.\n- public_ip_address - (Optional) Resource-type overrides passed unchanged to the module-created public IP. This slot uses the module call's name because network_public_ip_addresses already controls the supplied-IP READ and retains its existing string contract. Omitted or null inner fields use the child's tested defaults.\n- public_ip_address.network_public_ip_addresses - Type and API version for the child public IP writers.\n- public_ip_address.authorization_locks - Type and API version for child-owned locks.\n- public_ip_address.authorization_role_assignments - Type and API version for child-owned role assignments.\n- public_ip_address.insights_diagnostic_settings - Type and API version for child-owned diagnostic settings.\n- public_ip_address.resources_tags - Type and API version for the child's tag replacement action.\n\nPublic-IP locks and role assignments created directly by this Bastion module still use the top-level authorization_locks and authorization_role_assignments types.\n\n> \ud83d\udd34 Changing any WRITE key on an EXISTING deployment is a breaking change, not a routine bump. type is not a replacement trigger on azapi_resource (azapi 2.13.0 azapi_resource.go declares no RequiresReplace on it) and it carries no skip_on:\"update\" tag either, so a changed value forces a full PUT rather than replacing the resource. Plan it, read it, and do not apply it casually.\n>\n> \ud83d\udd34 The interface types are configurable to satisfy the AVM target checklist, but the BODIES sent at those types come from Azure/avm-utl-interfaces/azure 0.6.0 and are shaped for the default API versions. Overriding a type without checking that the body still validates against the new version is on the consumer.\n"
  type = object({
    authorization_locks            = optional(string, "Microsoft.Authorization/locks@2020-05-01")
    authorization_role_assignments = optional(string, "Microsoft.Authorization/roleAssignments@2022-04-01")
    insights_diagnostic_settings   = optional(string, "Microsoft.Insights/diagnosticSettings@2021-05-01-preview")
    network_bastion_hosts          = optional(string, "Microsoft.Network/bastionHosts@2024-05-01")
    network_public_ip_addresses    = optional(string, "Microsoft.Network/publicIPAddresses@2024-05-01")
    public_ip_address = optional(object({
      network_public_ip_addresses    = optional(string)
      authorization_locks            = optional(string)
      authorization_role_assignments = optional(string)
      insights_diagnostic_settings   = optional(string)
      resources_tags                 = optional(string)
    }), {})
  })
  default = {}
}

variable "retry" {
  description = "(Optional) Retry configuration for the resource operations, passed unchanged to the module-created public IP as well. The Bastion module defaults apply to both scopes; passing null delegates to the provider or child defaults.\n\nThe default error_message_regex list is:\n\n- ReferencedResourceNotProvisioned - a referenced resource is still provisioning.\n- PrincipalNotFound - the role assignment principal has not finished propagating through Entra ID. This covers the check that skip_service_principal_aad_check handled client-side under hashicorp/azurerm.\n"
  type = object({
    error_message_regex  = optional(list(string), ["ReferencedResourceNotProvisioned", "PrincipalNotFound"])
    interval_seconds     = optional(number, 10)
    max_interval_seconds = optional(number, 180)
  })
  default = {}
}

variable "role_assignments" {
  description = "A map of role assignments to create on the Azure Bastion Host and, when this module creates one, on its public IP address. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.\n\n- role_definition_id_or_name - The ID or name of the role definition to assign to the principal. Names are matched case-insensitively at the resource group of the Bastion host, so resource-group custom roles and inherited roles resolve, and the plan fails when a name does not resolve. Changing this value on an existing assignment replaces it with a new GUID, including writing the same role as an ID instead of its name.\n- principal_id - The ID of the principal to assign the role to. Changing it on an existing assignment replaces it with a new GUID.\n- name - (Optional) The name of the role assignment on the Bastion host, which must be a lowercase GUID. If not set, the module derives a GUID from the host, principal, role and delegated identity. An assignment adopted from AzureRM keeps its existing GUID on an unchanged upgrade. A name that you set is reused if the assignment is replaced. The copy on the module-created public IP never uses the same GUID, because role assignment names must be unique across scopes: it takes a different GUID derived from this name and the public IP.\n- description - (Optional) The description of the role assignment.\n- skip_service_principal_aad_check - (Optional) Preserves the AzureRM request behavior by sending principalType = \"ServicePrincipal\" when principal_type is unset. An explicit principal_type takes precedence. A PrincipalNotFound error from a principal that has not replicated yet is retried by var.retry. Defaults to false.\n- condition - (Optional) The condition which will be used to scope the role assignment.\n- condition_version - (Optional) The version of the condition syntax. Leave as null if you are not using a condition, if you are then valid values are '2.0'.\n- delegated_managed_identity_resource_id - (Optional) The delegated Azure Resource Id which contains a Managed Identity. This field is only used in cross-tenant scenarios. Changing it on an existing assignment replaces it with a new GUID.\n- principal_type - (Optional) The type of the principal_id. Possible values are User, Group and ServicePrincipal. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.\n\n> Note: only set skip_service_principal_aad_check to true if you are assigning a role to a service principal.\n"
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    name                                   = optional(string, null)
    description                            = optional(string, null)
    skip_service_principal_aad_check       = optional(bool, false)
    condition                              = optional(string, null)
    condition_version                      = optional(string, null)
    delegated_managed_identity_resource_id = optional(string, null)
    principal_type                         = optional(string, null)
  }))
  default = {}
}

variable "scale_units" {
  description = "The number of scale units for the Azure Bastion Host."
  type = number
  default = 2
}

variable "session_recording_enabled" {
  description = "Specifies whether session recording functionality is enabled for the Azure Bastion Host."
  type = bool
  default = false
}

variable "shareable_link_enabled" {
  description = "Specifies whether shareable link functionality is enabled for the Azure Bastion Host."
  type = bool
  default = false
}

variable "sku" {
  description = "The SKU of the Azure Bastion Host.\nValid values are 'Basic', 'Standard', 'Developer' or 'Premium'.\n"
  type = string
  default = "Basic"
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type = map(string)
  default = null
}

variable "timeouts" {
  description = "(Optional) Timeouts for the resource operations. Each value is a Go duration string, for example 30m or 1h.\n\n- create - (Optional) Timeout for create operations.\n- read   - (Optional) Timeout for read operations.\n- update - (Optional) Timeout for update operations.\n- delete - (Optional) Timeout for delete operations.\n\nThe shape is the flat TFFR7 one. Values are passed unchanged to the module-created public IP, which applies its own per-resource fallbacks for unset attributes.\n\nAn attribute left unset does NOT fall back to a single blanket value. It falls back PER RESOURCE to the timeout default of the hashicorp/azurerm v4.81.0 resource that resource replaced, so a migrated deployment keeps the timeouts it had. The fallbacks and their sources are in local.timeouts in locals.tf:\n\n- The Bastion host - create 30m, read 5m, update 30m, delete 30m (network/bastion_host_resource.go).\n- The management locks - create 30m, read 5m, update 30m, delete 30m (resource/management_lock_resource.go; it declares no Update timeout at all because every attribute is ForceNew, so the create value is reused).\n- The role assignments - create 30m, read 5m, update 30m, delete 30m (authorization/role_assignment_resource.go; same, no Update timeout declared).\n- The diagnostic settings - create 30m, read 5m, update 30m, delete 60m (monitor/monitor_diagnostic_setting_resource.go). Note the 60m delete, which is NOT the Bastion host's 30m. That asymmetry is the reason the fallbacks are per resource rather than one shared object.\n\nPassing null is equivalent to passing {}: every fallback applies. nullable = false is deliberately NOT set here -- TFFR7 requires this variable to accept null, and avm_interface_timeouts fails the build if it is set. local.timeouts_input in locals.tf absorbs the null so the fallback table below it never has to.\n"
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = {}
}

variable "tunneling_enabled" {
  description = "Specifies whether tunneling functionality is enabled for the Azure Bastion Host. (Native client support for SSH and RDP tunneling)"
  type = bool
  default = false
}

variable "virtual_network_id" {
  description = "The ID of the virtual the Developer SKU Bastion hosts is attached to. Required for the Developer SKU Only."
  type = string
  default = null
}

variable "zones" {
  description = "The availability zones where the Azure Bastion Host is deployed. Defaults to all three zones for zone redundancy. Bastion availability-zone support is region-specific; set zones = [] in regions that do not support zonal Bastion deployments, and for the Developer SKU. Zone settings cannot be changed after deployment. See https://learn.microsoft.com/azure/bastion/configuration-settings#availability-zones."
  type = set(string)
  default = ["1", "2", "3"]
}
