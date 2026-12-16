variable "audience" {
  description = "THIS IS A VARIABLE USED FOR A PREVIEW SERVICE/FEATURE, MICROSOFT MAY NOT PROVIDE SUPPORT FOR THIS, PLEASE CHECK THE PRODUCT DOCS FOR CLARIFICATION. Entra token-acquisition resource URI for the gateway (api:// or https://), not a JWT audience GUID or a /.default scope."
  type        = string
  default     = null
}

variable "auth_type" {
  description = "ARM authentication discriminator. Defaults to ProjectManagedIdentity; at authoring time, only ApiManagement is known to support it, but the module does not restrict it by category. Other values are AAD, AccessKey, AccountKey, ApiKey, CustomKeys, ManagedIdentity, None, OAuth2, PAT, SAS, ServicePrincipal and UsernamePassword. Verify service support for the selected category; accepting a value is not proof of runtime support."
  type        = string
  default     = "ProjectManagedIdentity"
}

variable "category" {
  description = "Case-sensitive ARM connection category; any nonblank value is accepted. Known categories at authoring time are documented by the 2025-04-01-preview ARM reference, plus Foundry's ApiManagement and AzureStorageAccount extensions. Examples include AzureOpenAI, AIServices, CognitiveSearch, AzureBlob, CosmosDb, OpenAI, ApiKey, CustomKeys, Git and ContainerRegistry. Other categories use the common body and caller metadata; verify support and required properties for the selected service and API version."
  type        = string
  default     = "ApiManagement"
}

variable "credentials" {
  description = "Sensitive, ephemeral credentials using exact ARM field names. Passed only through AzAPI's write-only sensitive_body; never put secrets in metadata or target. Defaults to empty.\n\n- AAD, None, ProjectManagedIdentity: no entries.\n- ApiKey, AccountKey: key.\n- AccessKey: accessKeyId and secretAccessKey.\n- ManagedIdentity: optional clientId and resourceId of a user-assigned managed identity.\n- OAuth2: clientId and clientSecret; optional authUrl, developerToken, password, refreshToken, tenantId, username as required by the service.\n- PAT: pat. SAS: sas.\n- ServicePrincipal: clientId, clientSecret and tenantId.\n- UsernamePassword: username and password; optional securityToken.\n- CustomKeys: arbitrary nonempty key/value entries, wrapped as credentials.keys.\n\nSupply at plan and apply, and increment credentials_version when rotating or changing credentials. Category-specific authentication and authorization remain the caller's responsibility.\n"
  type        = map(string)
  default     = {}
}

variable "credentials_version" {
  description = "Nonsecret credential revision. Change this value whenever credentials change so AzAPI sends the write-only credentials on update. The revision is stored in state; credentials are not."
  type        = string
  default     = "1"
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "ignore_body_changes" {
  description = "Body-relative dot paths ignored on the connection. Ignored configuration is not sent to Azure; changes take effect only after apply.\n\n- cognitiveservices_accounts_projects_connections - Connection body paths. Defaults to [] (send all properties). Ignore whole lists, not individual indices.\n"
  type = object({
    cognitiveservices_accounts_projects_connections = optional(list(string), [])
  })
  default = {}
}

variable "is_shared_to_all" {
  description = "Optional ARM isSharedToAll override. Null preserves category behavior: ApiManagement explicitly sends false; other categories omit the property and leave sharing to the API. This does not grant service access or configure identities."
  type        = bool
  default     = null
}

variable "location" {
  description = "Azure region for the module's telemetry deployment. May be null only when telemetry is disabled."
  type        = string
  default     = null
}

variable "metadata" {
  description = "Nonsecret service-specific ARM metadata. AzureStorageAccount, CosmosDb and CognitiveSearch default ApiType to Azure; pass ResourceId and location as needed for the target, plus ApiVersion for Search when required. Values are strings; JSON-encode structured metadata. APIM reserves models and deploymentInPath for its typed catalog inputs. Metadata is persisted in state and must not contain credentials."
  type        = map(string)
  default     = {}
}

variable "models" {
  description = "THIS IS A VARIABLE USED FOR A PREVIEW SERVICE/FEATURE, MICROSOFT MAY NOT PROVIDE SUPPORT FOR THIS, PLEASE CHECK THE PRODUCT DOCS FOR CLARIFICATION.\n\nStatic models keyed by the gateway deployment name accepted in the request body.\n\n- model_name - Nonblank underlying model name.\n- model_version - Optional underlying model version; defaults to an empty string.\n- model_format - Model provider format; defaults to OpenAI.\n\nAt least one model is required for ApiManagement; omit models for other categories. Agents select connectionName/gatewayDeploymentName, not the underlying model name.\n"
  type = map(object({
    model_name    = string
    model_version = optional(string, "")
    model_format  = optional(string, "OpenAI")
  }))
  default = {}
}

variable "name" {
  description = "THIS IS A VARIABLE USED FOR A PREVIEW SERVICE/FEATURE, MICROSOFT MAY NOT PROVIDE SUPPORT FOR THIS, PLEASE CHECK THE PRODUCT DOCS FOR CLARIFICATION. Project connection name: 3-33 alphanumeric, underscore or hyphen characters, starting with an alphanumeric character."
  type        = string
  default     = ""
}

variable "parent_id" {
  description = "THIS IS A VARIABLE USED FOR A PREVIEW SERVICE/FEATURE, MICROSOFT MAY NOT PROVIDE SUPPORT FOR THIS, PLEASE CHECK THE PRODUCT DOCS FOR CLARIFICATION. ARM resource ID of the existing Microsoft.CognitiveServices/accounts/projects project that owns the connection."
  type        = string
  default     = ""
}

variable "resource_types" {
  description = "AzAPI resource types and API versions owned by this submodule.\n\n- cognitiveservices_accounts_projects_connections - Project connection type and API version. The preview default follows Microsoft's APIM connection sample; the ApiManagement/ProjectManagedIdentity contract is absent from the published schema.\n"
  type = object({
    cognitiveservices_accounts_projects_connections = optional(string, "Microsoft.CognitiveServices/accounts/projects/connections@2025-04-01-preview")
  })
  default = {}
}

variable "retry" {
  description = "Retry configuration for the connection.\n\n- error_message_regex - Patterns matching errors to retry.\n- interval_seconds - Initial retry interval in seconds.\n- max_interval_seconds - Maximum retry interval in seconds.\n"
  type = object({
    error_message_regex  = optional(list(string), ["IfMatchPreconditionFailed", "RequestConflict", "CannotDeleteResource", "provisioning state is not terminal", "nested resources exist"])
    interval_seconds     = optional(number)
    max_interval_seconds = optional(number)
  })
  default = {}
}

variable "schema_validation_enabled" {
  description = "Override AzAPI request-body schema validation. Null retains the category/authentication-derived default: enabled only for categories in the authoring-time ARM schema when auth_type is not ProjectManagedIdentity. Explicit true or false takes precedence, including for preview or unknown categories. This does not bypass module input validation or establish Azure service support."
  type        = bool
  default     = null
}

variable "target" {
  description = "Connection target required by the selected service, without embedded credentials. For ApiManagement this must be an HTTPS Chat Completions base URL without query, fragment, trailing slash, deployment path or operation. Other ARM categories accept service-specific targets, not necessarily HTTPS URLs."
  type        = string
  default     = ""
}

variable "timeouts" {
  description = "Connection operation timeouts. Set to null to use provider defaults.\n\n- create - Create timeout.\n- read - Read timeout.\n- update - Update timeout.\n- delete - Delete timeout.\n"
  type = object({
    create = optional(string, "90m")
    read   = optional(string, "5m")
    update = optional(string, "90m")
    delete = optional(string, "90m")
  })
  default = {}
}
