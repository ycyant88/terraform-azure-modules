variable "avs_data_store" {
  description = "(Optional) Specifies whether the volume is enabled for Azure VMware Solution (AVS) datastore purposes. Default is false."
  type        = bool
  default     = false
}

variable "backup_policy_enforced" {
  description = "(Optional) Specifies whether the backup policy is enforced for the volume. Default is false."
  type        = bool
  default     = false
}

variable "backup_policy_resource_id" {
  description = "(Optional) The Azure Resource ID of the Backup Policy to associate with the volume. Default is null."
  type        = string
  default     = null
}

variable "backup_vault_resource_id" {
  description = "(Optional) The Azure Resource ID of the Backup Vault to associate with the volume. Default is null."
  type        = string
  default     = null
}

variable "capacity_pool_resource_id" {
  description = "(Required) The Azure Resource ID of the Capacity Pool where the volume should be placed."
  type        = string
  default     = ""
}

variable "cool_access" {
  description = "(Optional) Specifies whether the volume is cool access enabled. Default is false."
  type        = bool
  default     = false
}

variable "cool_access_retrieval_policy" {
  description = "(Optional) determines the data retrieval behavior from the cool tier to standard storage based on the read pattern for cool access enabled volumes. Possible values are default, never, onread or null. Default is null."
  type        = string
  default     = null
}

variable "coolness_period" {
  description = "(Optional) Specifies the number of days after which data that is not accessed by clients will be tiered. Values must be between 2 and 183. Default is null."
  type        = number
  default     = null
}

variable "creation_token" {
  description = "A unique file path for the volume. Used when creating mount targets. This must be 1-80 characters in length, start with a letter and can only contain alphanumeric characters and hyphens."
  type        = string
  default     = ""
}

variable "default_group_quota_in_kibs" {
  description = "(Optional) Default group quota for volume in KiBs. If default_quota_enabled is set, the minimum value of 4 KiBs applies. Default is 0."
  type        = number
  default     = 0
}

variable "default_quota_enabled" {
  description = "(Optional) Specifies if default quota is enabled for the volume. Default is false."
  type        = bool
  default     = false
}

variable "default_user_quota_in_kibs" {
  description = "(Optional) Default user quota for volume in KiBs. If default_quota_enabled is set, the minimum value of 4 KiBs applies. Default is 0."
  type        = number
  default     = 0
}

variable "delete_base_snapshot" {
  description = "(Optional) If enabled (true) the snapshot the volume was created from will be automatically deleted after the volume create operation has finished. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_sub_volumes" {
  description = "(Optional) Flag indicating whether sub volume operations are enabled on the volume. Default is false."
  type        = bool
  default     = false
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "encryption_key_source" {
  description = "(Optional) Source of key used to encrypt data in volume. Applicable if NetApp account has encryption.keySource = Microsoft.KeyVault. Possible values (case-insensitive) are: Microsoft.NetApp & Microsoft.KeyVault. Default is Microsoft.NetApp."
  type        = string
  default     = "Microsoft.NetApp"
}

variable "export_policy_rules" {
  description = "  (Optional) A map of export policy rules for the volume. Default is {}.\n\n  > The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.\n\n  - rule_index      - The index (number) of the rule. Must be unique.\n  - allowed_clients - The list of allowed clients. Must be IP addresses or CIDR ranges.\n  - chown_mode      - (Optional) The chown mode of the rule. Possible values are Restricted or Unrestricted. This variable specifies who is authorized to change the ownership of a file. Restricted - Only root user can change the ownership of the file. Unrestricted - Non-root users can change ownership of files that they own.\n  - cifs            - (Optional) Specifies whether CIFS protocol is allowed.\n  - nfsv3          - (Optional) Specifies whether NFSv3 protocol is allowed. Enable only for NFSv3 type volumes.\n  - nfsv41         - (Optional) Specifies whether NFSv4.1 protocol is allowed. Enable only for NFSv4.1 type volumes.\n  - has_root_access - (Optional) Specifies whether root access is allowed.\n  - kerberos5i_ro   - (Optional) Specifies whether Kerberos 5i read-only is allowed.\n  - kerberos5i_rw   - (Optional) Specifies whether Kerberos 5i read-write is allowed.\n  - kerberos5p_ro   - (Optional) Specifies whether Kerberos 5p read-only is allowed.\n  - kerberos5p_rw   - (Optional) Specifies whether Kerberos 5p read-write is allowed.\n  - kerberos5_ro    - (Optional) Specifies whether Kerberos 5 read-only is allowed.\n  - kerberos5_rw    - (Optional) Specifies whether Kerberos 5 read-write is allowed.\n  - unix_ro         - (Optional) Specifies whether UNIX read-only is allowed.\n  - unix_rw         - (Optional) Specifies whether UNIX read-write is allowed.\n\n"
  type = map(object({
    rule_index      = number
    allowed_clients = list(string)
    chown_mode      = optional(string)
    cifs            = optional(bool)
    nfsv3           = optional(bool)
    nfsv41          = optional(bool)
    has_root_access = optional(bool)
    kerberos5i_ro   = optional(bool)
    kerberos5i_rw   = optional(bool)
    kerberos5p_ro   = optional(bool)
    kerberos5p_rw   = optional(bool)
    kerberos5_ro    = optional(bool)
    kerberos5_rw    = optional(bool)
    unix_ro         = optional(bool)
    unix_rw         = optional(bool)
  }))
  default = {}
}

variable "is_large_volume" {
  description = "(Optional) Specifies whether the volume is a large volume. Default is false."
  type        = bool
  default     = false
}

variable "kerberos_enabled" {
  description = "(Optional) Specifies whether the volume is Kerberos enabled. Default is false."
  type        = bool
  default     = false
}

variable "key_vault_private_endpoint_resource_id" {
  description = "(Optional) The Azure Resource ID of the Private Endpoint to access the required Key Vault. Required if encryption_key_source is set to Microsoft.KeyVault. Default is null. Example: /subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg1/providers/Microsoft.Network/privateEndpoints/pep-kvlt-001."
  type        = string
  default     = null
}

variable "ldap_enabled" {
  description = "(Optional) Specifies whether the volume is LDAP enabled. Default is false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region where the resource should be deployed."
  type        = string
  default     = ""
}

variable "name" {
  description = "(Required) The name of the volume."
  type        = string
  default     = ""
}

variable "network_features" {
  description = "(Optional) Specifies the network features of the volume Possible values are: Basic or Standard. Default is Standard."
  type        = string
  default     = "Standard"
}

variable "protocol_types" {
  description = "(Optional) The set of protocol types for the volume. Possible values are NFSv3, NFSv4.1, CIFS. Default is NFSv3."
  type        = set(string)
  default     = ["NFSv3"]
}

variable "proximity_placement_group_resource_id" {
  description = "(Optional) The resource ID of the Proximity Placement Group the volume should be placed in. Default is null."
  type        = string
  default     = null
}

variable "security_style" {
  description = "(Optional) The security style of the volume. Possible values are NTFS or Unix. Defaults to Unix for NFS volumes or NTFS for CIFS and dual protocol volumes via local.security_style in module which uses the var.protocol_types values to set this value accordingly. Default is null."
  type        = string
  default     = null
}

variable "service_level" {
  description = "(Optional) The service level of the volume. Possible values are Standard, Premium or Ultra. Defaults to Standard."
  type        = string
  default     = "Standard"
}

variable "smb_access_based_enumeration_enabled" {
  description = "(Optional) Specifies whether SMB access-based enumeration is enabled. Only support on SMB or dual protocol volumes. Default is false."
  type        = bool
  default     = false
}

variable "smb_continuously_available" {
  description = "(Optional) Specifies whether the volume is continuously available. Only supported on SMB volumes. Default is false."
  type        = bool
  default     = false
}

variable "smb_encryption" {
  description = "(Optional) Enables encryption for in-flight smb3 data. Only support on SMB or dual protocol volumes. Default is false."
  type        = bool
  default     = false
}

variable "smb_non_browsable" {
  description = "(Optional) Enables non-browsable property for SMB Shares. Only support on SMB or dual protocol volumes. Default is false."
  type        = bool
  default     = false
}

variable "snapshot_directory_visible" {
  description = "(Optional) If enabled (true) the volume will contain a read-only snapshot directory which provides access to each of the volume's snapshots. Default is true."
  type        = bool
  default     = true
}

variable "snapshot_policy_resource_id" {
  description = "(Optional) The Azure Resource ID of the Snapshot Policy to associate with the volume. Default is null."
  type        = string
  default     = null
}

variable "subnet_resource_id" {
  description = "The Azure Resource ID of the Subnet where the volume should be placed. Subnet must have the delegation Microsoft.NetApp/volumes."
  type        = string
  default     = ""
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type        = map(string)
  default     = null
}

variable "throughput_mibps" {
  description = "(Optional) Maximum throughput in MiB/s that can be achieved by this volume and this will be accepted as input only for manual qosType volume. Default is null."
  type        = number
  default     = null
}

variable "unix_permissions" {
  description = "  UNIX permissions for NFS volume accepted in octal 4 digit format.\n\n  First digit selects the set user ID(4), set group ID (2) and sticky (1) attributes.\n\n  Second digit selects permission for the owner of the file: read (4), write (2) and execute (1).\n\n  Third selects permissions for other users in the same group.\n\n  The fourth for other users not in the group.\n\n  0755 - gives read/write/execute permissions to owner and read/execute to group and other users.\n\n  For more information, see https://learn.microsoft.com/azure/azure-netapp-files/configure-unix-permissions-change-ownership-mode and https://wikipedia.org/wiki/File-system_permissions#Numeric_notation.\n\n  Default is 0770.\n"
  type        = string
  default     = "0770"
}

variable "volume_size_in_gib" {
  description = "(Optional) The size of the volume in Gibibytes (GiB). Default is 50 GiB."
  type        = number
  default     = 50
}

variable "volume_spec_name" {
  description = "(Optional) Volume spec name is the application specific designation or identifier for the particular volume in a volume group for e.g. data, log. Default is null."
  type        = string
  default     = null
}

variable "volume_type" {
  description = "(Optional) What type of volume is this. For destination volumes in Cross Region Replication, set type to DataProtection. Default is null."
  type        = string
  default     = ""
}

variable "zone" {
  description = "(Optional) The number of the availability zone where the volume should be created. Possible values are 1, 2, 3 or null. Default is null."
  type        = number
  default     = null
}
