variable "account_credentials" {
  description = "This is the primary object for defining admin credentials for the VM. It supports both windows and linux configurations with the following logic:\n- For Both Windows and Linux:\n  - If a username is provided, it will be used as the admin username, otherwise azureadmin will be the default.\n  - If password or ssh public keys are not provided and the var.account_credentials.admin_credentials.generate_admin_password_or_ssh_key flag is true (default), a password or ssh private key will be generated and can be accessed via outputs.\n  - If a key vault configuration is set, the provided or generated credential objects will be stored in the key vault using the provided details.\n- For Windows:\n  - Password authentication is always enabled.\n- For Linux:\n  - Password authentication is disabled by default. If you want to use password authentication, set password_authentication_disabled to false.\n  - If password authentication is disabled, ssh public keys are required. If not provided, a new private key will be generated and can be accessed via outputs when the var.account_credentials.admin_credentials.generate_admin_password_or_ssh_key flag is true (default).\n  - If password authentication is enabled, any provided ssh public keys will cause a validation error. This is a limitation of the azurerm_linux_virtual_machine resource which requires either password or ssh key authentication, not both.\n\nSchema:\n- admin_credentials\n  - username: string (optional, default: azureuser) = (optional) The username for the admin account. If not provided, azureuser will be used for the default administrative account.\n  - password: string (optional, default: null) = (optional) The password for the admin account. If not provided, a password will be generated. Only valid for Linux when password_authentication_disabled = false.\n  - ssh_keys: list(string) (optional, default: []) = (optional) The SSH public keys for the admin account. If not provided, a new private key will be generated. Only valid when password_authentication_disabled = true and only valid for Linux virtual machines.\n  - generate_admin_password_or_ssh_key: bool (optional, default: true) = (optional) A flag to indicate whether to generate a password or SSH key for the admin account. If set to true, a password or SSH key will be auto-generated. If set to false, the provided password or SSH keys will be used.\n- key_vault_configuration = Object (optional, default: null) = (optional) The configuration for storing credentials in an Azure Key Vault. If not provided, credentials will not be stored in Key Vault as part of this module.\n  - resource_id: string (required) = (required) The resource ID of the Key Vault where the credentials will be stored.\n  - dns_suffix: string (optional, default: vault.azure.net) = (optional) The Key Vault data plane DNS suffix for the target cloud. The secrets are written through the data plane, which is addressed by host name rather than by resource ID. Override this in a sovereign cloud, for example vault.usgovcloudapi.net.\n  - secret_configuration = Object (optional, default: null) = (optional) The secret configuration that is used when storing credentials in the Key Vault.\n    - name: string (optional, default: null) = (optional) The name of the secret in the Key Vault. If not provided, a name will be generated using the pattern <vm name>-<admin username>-<password | ssh-private-key>.\n    - expiration_date_length_in_days: number (optional, default: 45) = (optional) The number of days until the secret expires. If not provided, the default is 45 days.\n    - content_type: string (optional, default: text/plain) = (optional) The content type of the secret. If not provided, the default is text/plain.\n    - not_before_date: string (optional, default: null) = (optional) The date before which the secret is not valid. If not provided, the default is null.\n    - tags: map(string) (optional, default: {}) = (optional) The tags to apply to the secret in the Key Vault. If not provided, the default is an empty map.\n- password_authentication_disabled: bool (optional, default: true) = (optional) A flag to indicate whether password authentication is disabled. This is only valid for Linux virtual machines. If set to true, password authentication will be disabled and SSH key authentication will be used. If set to false, password authentication will be enabled and SSH key authentication will be ignored.\n\nInput Examples:\n#no configuration = default username, generated password, password available via output\n\n# Linux, password auth allowed, generated password stored in vault using a custom secret name\naccount_credentials = {\n  key_vault_configuration = {\n    resource_id = module.avm_res_keyvault_vault.resource_id\n    secret_configuration = {\n      name         = \"vault-pub-key-test\"\n    }\n  }\n  password_authentication_disabled = false\n}\n\n# Windows custom username and password, no vaulting\naccount_credentials = {\n  admin_credentials = {\n    username = \"testuser\"\n    password = \"testValue123!\"\n  }\n}\n"
  type = object({
    admin_credentials = optional(object({
      username                           = optional(string, "azureuser")
      password                           = optional(string, null)
      ssh_keys                           = optional(list(string), [])
      generate_admin_password_or_ssh_key = optional(bool, true) # Use of flag is required to avoid known after apply issues
    }), {})
    key_vault_configuration = optional(object({
      resource_id = string
      dns_suffix  = optional(string, "vault.azure.net")
      secret_configuration = optional(object({
        name                           = optional(string, null)
        expiration_date_length_in_days = optional(number, 45)
        content_type                   = optional(string, "text/plain")
        not_before_date                = optional(string, null)
        tags                           = optional(map(string), {})
      }), {})
    }), null)
    password_authentication_disabled = optional(bool, true)
    #future addditional user credentials map?
  })
  default = {}
}

variable "additional_unattend_contents" {
  description = "List of objects representing unattend content settings\n\n- content (Required) - The XML formatted content that is added to the unattend.xml file for the specified path and component. Changing this forces a new resource to be created.\n- setting (Required) - The name of the setting to which the content applies. Possible values are AutoLogon and FirstLogonCommands. Changing this forces a new resource to be created.\n\nExample Inputs:\nhcl\n#Example Reboot\nadditional_unattend_contents = [\n  {\n    content = \"<FirstLogonCommands><SynchronousCommand><CommandLine>shutdown /r /t 0 /c \\\"initial reboot\\\"</CommandLine><Description>reboot</Description><Order>1</Order></SynchronousCommand></FirstLogonCommands>\"\n    setting = \"FirstLogonCommands\"\n  }\n]\n\n"
  type = list(object({
    content = string
    setting = string
  }))
  default = []
}

variable "admin_password" {
  description = "DEPRECATED:  This input has been moved to account_credentials.admin_credentials.password and will be removed with the release of version v1.0.0. Password to use for the default admin account created for the virtual machine. Passing this as a key vault secret value is recommended."
  type        = string
  default     = null
}

variable "admin_ssh_keys" {
  description = "DEPRECATED:  This input has been moved to account_credentials.admin_credentials.ssh_keys and will be removed with the release of version v1.0.0.\nA list of objects defining one or more ssh public keys\n\n- public_key (Required) - The Public Key which should be used for authentication, which needs to be at least 2048-bit and in ssh-rsa format. Changing this forces a new resource to be created.\n- username (Required) - The Username for which this Public SSH Key should be configured. Changing this forces a new resource to be created. The Azure VM Agent only allows creating SSH Keys at the path /home/{admin_username}/.ssh/authorized_keys. As such this public key will be written to the authorized keys file. If no username is provided this module will use var.admin_username.\n\nExample Input:\n\nhcl\nadmin_ssh_keys = [\n  {\n    public_key = \"<base64 string for the key>\"\n    username   = \"exampleuser\"\n  },\n  {\n    public_key = \"<base64 string for the next user key>\"\n    username   = \"examleuser2\"\n  }\n]\n\n"
  type = list(object({
    public_key = string
    username   = string
  }))
  default = []
}

variable "admin_username" {
  description = "DEPRECATED:  This input has been moved to account_credentials.admin_credentials.username and will be removed with the release of version v1.0.0. Name to use for the default admin account created for the virtual machine"
  type        = string
  default     = "azureuser"
}

variable "allow_extension_operations" {
  description = "(Optional) Should Extension Operations be allowed on this Virtual Machine? Defaults to true."
  type        = bool
  default     = true
}

variable "automatic_updates_enabled" {
  description = "(Optional) Specifies if Automatic Updates are Enabled for the Windows Virtual Machine. Changing this forces a new resource to be created. Defaults to true when neither this input nor the deprecated enable_automatic_updates input is set."
  type        = bool
  default     = null
}

variable "availability_set_resource_id" {
  description = "(Optional) Specifies the Azure Resource ID of the Availability Set in which the Virtual Machine should exist. Cannot be used along with new_availability_set, new_capacity_reservation_group, capacity_reservation_group_id, virtual_machine_scale_set_id, zone. The module does not recreate the virtual machine when this changes."
  type        = string
  default     = null
}

variable "avm_managed_migration_enabled" {
  description = "(Optional) Set to true for a single apply when upgrading from a module version that wrote the generated credential secrets with azurerm_key_vault_secret. The module then adopts the existing secrets into azapi_data_plane_resource instead of failing with Resource already exists.\n\nLeave this false on a new deployment. An import cannot adopt a secret that does not exist yet, so enabling it before the secrets exist fails at plan time.\n\nThe flag is only read while a secret is still unmanaged, so it is a no-op once the upgrade has been applied and can be removed at your convenience.\n"
  type        = bool
  default     = false
}

variable "azure_backup_configurations" {
  description = "This object describes the backup configuration to use for this VM instance. Provide the backup details for configuring the backup. It defaults to null.\n\n- <map_key> - An arbitrary map key to avoid Terraform issues with values that must be known before apply.\n  - recovery_vault_resource_id - (Required) - The Azure Resource ID of the recovery services vault where the backup will be stored. Changing the vault causes the old protected item to follow the configured destroy behavior: it is deleted by default or retained when retain_backup_data_on_destroy is true.\n  - resource_group_name - (Optional) - This value is deprecated and will be removed in future versions as the VM resource group name will be used.\n  - recovery_vault_name - (Optional) - This value is deprecated and will be removed in future versions as the RSV information will be pulled from the RSV resource id. The name of the recovery services vault where the backup will be stored.\n  - backup_policy_resource_id - (Optional) - Required during creation, but can be optional when the protection state is not ProtectionStopped.\n  - exclude_disk_luns   - (Optional) - A list of Disk Logical Unit Numbers (LUN) to be excluded from VM Protection. Only one of exclude_disk_luns or include_disk_luns can be set. If both are set then only the exclude_disk_luns value will be used.\n  - include_disk_luns   - (Optional) - A list of Disk Logical Unit Numbers (LUN) to be included for VM Protection. Only one of exclude_disk_luns or include_disk_luns can be set. If both are set then only the exclude_disk_luns value will be used.\n  - retain_backup_data_on_destroy - (Optional) - When true, destroying the module stops protection and retains the existing recovery points instead of deleting the protected item. Use this for immutable vaults or whenever backup data must outlive the VM. Retained backup data can continue to incur charges. Defaults to false.\n\n\nExample Input:\nhcl\nazure_backup_configurations = {\n  arbitrary_key = {\n    recovery_vault_resource_id    = azurerm_recovery_services_vault.test_vault.id\n    backup_policy_resource_id     = azurerm_backup_policy_vm.test_policy.id\n    exclude_disk_luns             = [0, 1]\n    retain_backup_data_on_destroy = true\n  }\n}\n\n"
  type = map(object({
    resource_group_name           = optional(string, null)
    recovery_vault_name           = optional(string, null)
    recovery_vault_resource_id    = string
    backup_policy_resource_id     = optional(string, null)
    exclude_disk_luns             = optional(list(number), null)
    include_disk_luns             = optional(list(number), null)
    retain_backup_data_on_destroy = optional(bool, false)
  }))
  default = {}
}

variable "boot_diagnostics" {
  description = "(Optional) Enable or Disable boot diagnostics."
  type        = bool
  default     = false
}

variable "boot_diagnostics_storage_account_uri" {
  description = "(Optional) The Primary/Secondary Endpoint for the Azure Storage Account which should be used to store Boot Diagnostics, including Console Output and Screenshots from the Hypervisor. Passing a null value will Utilize a managed storage account for diags."
  type        = string
  default     = null
}

variable "bypass_platform_safety_checks_on_user_schedule_enabled" {
  description = "(Optional) Specifies whether to skip platform scheduled patching when a user schedule is associated with the VM. This value can only be set to true when patch_mode is set to AutomaticByPlatform"
  type        = bool
  default     = false
}

variable "capacity_reservation_group_resource_id" {
  description = "(Optional) Specifies the Azure Resource ID of the Capacity Reservation Group with the Virtual Machine should be allocated to. Cannot be used with availability_set_id or proximity_placement_group_id"
  type        = string
  default     = null
}

variable "computer_name" {
  description = "(Optional) Specifies the Hostname which should be used for this Virtual Machine. If unspecified this defaults to the value for the vm_name field. If the value of the vm_name field is not a valid computer_name, then you must specify computer_name. Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "custom_data" {
  description = "(Optional) The Base64 encoded Custom Data for building this virtual machine. Changing this forces a new resource to be created"
  type        = string
  default     = null
}

variable "data_disk_existing_disks" {
  description = "A map of objects used to define one or more existing data disks for attachment to the virtual machine. This will not create the disks but will instead attach previously created disks to the virtual machine using their resource Ids. Lun numbers need to be unique across all disks include disks created as part of the module.\n- <map key> - Use a custom map key to define each data disk\n  - caching (Required) - Specifies the caching requirements for this Data Disk. Possible values include None, ReadOnly and ReadWrite\n  - lun (Required) - The Logical Unit Number of the Data Disk, which needs to be unique within the Virtual Machine. Changing this forces a new resource to be created.\n  - managed_disk_resource_id (Required) - The Azure Resource ID of the existing Managed Disk to attach to the Virtual Machine. Changing this forces a new resource to be created.\n  - disk_attachment_create_option (Optional) - The disk attachment create Option of the Data Disk, such as Empty or Attach. Defaults to Attach. Changing this forces a new resource to be created.\n  - write_accelerator_enabled (Optional) - Should Write Accelerator be enabled for this Data Disk? Defaults to false. Changing this forces a new resource to be created.\n"
  type = map(object({
    caching                       = string
    managed_disk_resource_id      = string
    lun                           = number
    disk_attachment_create_option = optional(string, "Attach")
    write_accelerator_enabled     = optional(bool, false)
  }))
  default = {}
}

variable "data_disk_managed_disks" {
  description = "This variable is a map of objects used to define one or more data disks for creation and attachment to the virtual machine.\n\n- <map key> - Use a custom map key to define each data disk\n  - caching (Required) - Specifies the caching requirements for this Data Disk. Possible values include None, ReadOnly and ReadWrite\n  - lun (Required) - The Logical Unit Number of the Data Disk, which needs to be unique within the Virtual Machine. Changing this forces a new resource to be created.\n  - name (Required) - Specifies the name of the Managed Disk. Changing this forces a new resource to be created.\n  - storage_account_type (Required) - The type of storage to use for the managed disk. Possible values are Standard_LRS, StandardSSD_ZRS, Premium_LRS, PremiumV2_LRS, Premium_ZRS, StandardSSD_LRS or UltraSSD_LRS\n  - create_option (Optional) - The method to use when creating the managed disk. Changing this forces a new resource to be created. Possible values include: 1. Import - Import a VHD file in to the managed disk (VHD specified with source_uri). 2.ImportSecure - Securely import a VHD file in to the managed disk (VHD specified with source_uri). 3. Empty - Create an empty managed disk. 4. Copy - Copy an existing managed disk or snapshot (specified with source_resource_id). 5. FromImage - Copy a Platform Image (specified with image_reference_id) 6. Restore - Set by Azure Backup or Site Recovery on a restored disk (specified with source_resource_id). 7. Upload - Upload a VHD disk with the help of SAS URL (to be used with upload_size_bytes).\n  - disk_access_resource_id (Optional) - The ID of the disk access resource for using private endpoints on disks. disk_access_resource_id is only supported when network_access_policy is set to AllowPrivate.\n  - disk_attachment_create_option (Optional) - The disk attachment create Option of the Data Disk, such as Empty or Attach. Defaults to Attach. Changing this forces a new resource to be created.\n  - disk_encryption_set_resource_id (Optional) - The resource ID of the Disk Encryption Set which should be used to Encrypt this OS Disk.\n  - disk_iops_read_only (Optional) - The number of IOPS allowed across all VMs mounting the shared disk as read-only; only settable for UltraSSD disks and PremiumV2 disks with shared disk enabled. One operation can transfer between 4k and 256k bytes.\n  - disk_iops_read_write (Optional) - The number of IOPS allowed for this disk; only settable for UltraSSD disks and PremiumV2 disks. One operation can transfer between 4k and 256k bytes.\n  - disk_mbps_read_only (Optional) - The bandwidth allowed across all VMs mounting the shared disk as read-only; only settable for UltraSSD disks and PremiumV2 disks with shared disk enabled. MBps means millions of bytes per second.\n  - disk_mbps_read_write (Optional) - The bandwidth allowed for this disk; only settable for UltraSSD disks and PremiumV2 disks. MBps means millions of bytes per second.\n  - disk_size_gb (Optional) - (Required for a new managed disk) - Specifies the size of the managed disk to create in gigabytes. If create_option is Copy or FromImage, then the value must be equal to or greater than the source's size. The size can only be increased.If No Downtime Resizing is not available, be aware that changing this value is disruptive if the disk is attached to a Virtual Machine. The VM will be shut down and de-allocated as required by Azure to action the change. Terraform will attempt to start the machine again after the update if it was in a running state when the apply was started. When upgrading disk_size_gb from value less than 4095 to a value greater than 4095, the disk will be detached from its associated Virtual Machine as required by Azure to action the change. Terraform will attempt to reattach the disk again after the update.\n  - gallery_image_reference_resource_id (Optional) - ID of a Gallery Image Version to copy when create_option is FromImage. This field cannot be specified if image_reference_id is specified. Changing this forces a new resource to be created.\n  - hyper_v_generation (Optional) - The HyperV Generation of the Disk when the source of an Import or Copy operation targets a source that contains an operating system. Possible values are V1 and V2. For ImportSecure it must be set to V2. Changing this forces a new resource to be created.\n  - image_reference_resource_id (Optional) - ID of an existing platform/marketplace disk image to copy when create_option is FromImage. This field cannot be specified if gallery_image_reference_resource_id is specified. Changing this forces a new resource to be created.\n  - inherit_tags (Optional) - Defaults to true.  Set this to false if only the tags defined on this resource should be applied.\n  - lock_level (Optional) - Set this value to override the resource level lock value.  Possible values are CanNotDelete, and ReadOnly.\n  - lock_name (Optional) - The name for the lock on this disk\n  - logical_sector_size (Optional) - Logical Sector Size. Possible values are: 512 and 4096. Defaults to 4096. Changing this forces a new resource to be created. Setting logical sector size is supported only with UltraSSD_LRS disks and PremiumV2_LRS disks.\n  - max_shares (Optional) - The maximum number of VMs that can attach to the disk at the same time. Value greater than one indicates a disk that can be mounted on multiple VMs at the same time. Premium SSD maxShares limit: P15 and P20 disks: 2. P30,P40,P50 disks: 5. P60,P70,P80 disks: 10. For ultra disks the max_shares minimum value is 1 and the maximum is 5.\n  - network_access_policy (Optional) - Policy for accessing the disk via network. Allowed values are AllowAll, AllowPrivate, and DenyAll.\n  - on_demand_bursting_enabled (Optional) - Specifies if On-Demand Bursting is enabled for the Managed Disk.\n  - optimized_frequent_attach_enabled (Optional) - Specifies whether this Managed Disk should be optimized for frequent disk attachments (where a disk is attached/detached more than 5 times in a day). Defaults to false. Setting optimized_frequent_attach_enabled to true causes the disks to not align with the fault domain of the Virtual Machine, which can have operational implications.\n  - os_type (Optional) - Specify a value when the source of an Import, ImportSecure or Copy operation targets a source that contains an operating system. Valid values are Linux or Windows.\n  - performance_plus_enabled (Optional) - Specifies whether Performance Plus is enabled for this Managed Disk. Defaults to false. Changing this forces a new resource to be created. performance_plus_enabled can only be set to true when using a Managed Disk with an Ultra SSD.\n  - public_network_access_enabled (Optional) - Whether it is allowed to access the disk via public network. Defaults to true.\n  - resource_group_name (Optional) - Specify a resource group name if the data disk should be created in a separate resource group from the virtual machine\n  - secure_vm_disk_encryption_set_resource_id (Optional) - The ID of the Disk Encryption Set which should be used to Encrypt this OS Disk when the Virtual Machine is a Confidential VM. Conflicts with disk_encryption_set_id. Changing this forces a new resource to be created. secure_vm_disk_encryption_set_resource_id can only be specified when security_type is set to ConfidentialVM_DiskEncryptedWithCustomerKey.\n  - security_type (Optional) - Security Type of the Managed Disk when it is used for a Confidential VM. Possible values are ConfidentialVM_VMGuestStateOnlyEncryptedWithPlatformKey, ConfidentialVM_DiskEncryptedWithPlatformKey and ConfidentialVM_DiskEncryptedWithCustomerKey. Changing this forces a new resource to be created. When security_type is set to ConfidentialVM_DiskEncryptedWithCustomerKey the value of create_option must be one of FromImage or ImportSecure. security_type cannot be specified when trusted_launch_enabled is set to true. secure_vm_disk_encryption_set_id must be specified when security_type is set to ConfidentialVM_DiskEncryptedWithCustomerKey.\n  - source_resource_id (Optional) - The ID of an existing Managed Disk or Snapshot to copy when create_option is Copy or the recovery point to restore when create_option is Restore. Changing this forces a new resource to be created.\n  - source_uri (Optional) - URI to a valid VHD file to be used when create_option is Import or ImportSecure. Changing this forces a new resource to be created.\n  - storage_account_resource_id (Optional) - The ID of the Storage Account where the source_uri is located. Required when create_option is set to Import or ImportSecure. Changing this forces a new resource to be created.\n  - tags (Optional) - A mapping of tags to assign to the resource.\n  - tier (Optional) - The disk performance tier to use. Possible values are documented at https://docs.microsoft.com/azure/virtual-machines/disks-change-performance. This feature is currently supported only for premium SSDs.Changing this value is disruptive if the disk is attached to a Virtual Machine. The VM will be shut down and de-allocated as required by Azure to action the change. Terraform will attempt to start the machine again after the update if it was in a running state when the apply was started.\n  - trusted_launch_enabled (Optional) - Specifies if Trusted Launch is enabled for the Managed Disk. Changing this forces a new resource to be created. Trusted Launch can only be enabled when create_option is FromImage or Import\n  - upload_size_bytes (Optional) - Specifies the size of the managed disk to create in bytes. Required when create_option is Upload. The value must be equal to the source disk to be copied in bytes. Source disk size could be calculated with ls -l or wc -c. More information can be found at Copy a managed disk. Changing this forces a new resource to be created.\n  - write_accelerator_enabled (Optional) - Specifies if Write Accelerator is enabled on the disk. This can only be enabled on Premium_LRS managed disks with no caching and M-Series VMs. Defaults to false.\n  - encryption_settings = (Optional) List of encryption objects with the following attributes:\n    -  disk_encryption_key_vault_secret_url (Required) - The URL to the Key Vault Secret used as the Disk Encryption Key. This can be found as the id on the azurerm_key_vault_secret resource.\n    -  disk_encryption_key_vault_resource_id (Required) - The ID of the source Key Vault. This can be found as the id on the azurerm_key_vault resource.\n    -  key_encryption_key_vault_secret_url (Required) - The URL to the Key Vault Key used as the Key Encryption Key. This can be found as the id on the azurerm_key_vault_key resource.\n    -  key_encryption_key_vault_resource_id (Required) - The ID of the source Key Vault. This can be found as the id on the azurerm_key_vault resource.\n  - role_assignments = (Optional) - Map of role assignments to assign to this disk\n    - <map key> - Use a custom map key to define each role assignment configuration assigned to the system managed identity of this virtual machine\n      - role_definition_id_or_name                 = (Required) - The Scoped-ID of the Role Definition or the built-in role name. Changing this forces a new resource to be created. Conflicts with role_definition_name\n      - scope_resource_id                          = (Required) - The scope at which the System Managed Identity Role Assignment applies to, such as /subscriptions/0b1f6471-1bf0-4dda-aec3-111122223333, /subscriptions/0b1f6471-1bf0-4dda-aec3-111122223333/resourceGroups/myGroup, or /subscriptions/0b1f6471-1bf0-4dda-aec3-111122223333/resourceGroups/myGroup/providers/Microsoft.Compute/virtualMachines/myVM, or /providers/Microsoft.Management/managementGroups/myMG. Changing this forces a new resource to be created.\n      - condition                                  = (Optional) - The condition that limits the resources that the role can be assigned to. Changing this forces a new resource to be created.\n      - condition_version                          = (Optional) - The version of the condition. Possible values are 1.0 or 2.0. Changing this forces a new resource to be created.\n      - description                                = (Optional) - The description for this Role Assignment. Changing this forces a new resource to be created.\n      - skip_service_principal_aad_check           = (Optional) - If the principal_id is a newly provisioned Service Principal set this value to true to skip the Azure Active Directory check which may fail due to replication lag. This argument is only valid if the principal_id is a Service Principal identity. Defaults to true.\n      - delegated_managed_identity_resource_id     = (Optional) - The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created.\n      - principal_type                             = (Optional) - The type of the principal_id. Possible values are User, Group and ServicePrincipal. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.\n\nExample Inputs:\n\nhcl\n#Create a new empty disk and attach it as lun 0\ndata_disk_managed_disks = {\n  disk1 = {\n    name                 = \"testdisk1-win-lun0\"\n    storage_account_type = \"Premium_LRS\"\n    lun                  = 0\n    caching              = \"ReadWrite\"\n    disk_size_gb         = 32\n  }\n}\n\n"
  type = map(object({
    caching                                   = string
    lun                                       = number
    name                                      = string
    storage_account_type                      = string
    create_option                             = optional(string, "Empty")
    disk_access_resource_id                   = optional(string)
    disk_attachment_create_option             = optional(string)
    disk_encryption_set_resource_id           = optional(string) #this is currently a preview feature in the provider
    disk_iops_read_only                       = optional(number, null)
    disk_iops_read_write                      = optional(number, null)
    disk_mbps_read_only                       = optional(number, null)
    disk_mbps_read_write                      = optional(number, null)
    disk_size_gb                              = optional(number, 128)
    gallery_image_reference_resource_id       = optional(string)
    hyper_v_generation                        = optional(string)
    image_reference_resource_id               = optional(string)
    inherit_tags                              = optional(bool, true)
    lock_level                                = optional(string, null)
    lock_name                                 = optional(string, null)
    logical_sector_size                       = optional(number, null)
    max_shares                                = optional(number)
    network_access_policy                     = optional(string)
    on_demand_bursting_enabled                = optional(bool)
    optimized_frequent_attach_enabled         = optional(bool, false)
    os_type                                   = optional(string)
    performance_plus_enabled                  = optional(bool, false)
    public_network_access_enabled             = optional(bool)
    resource_group_name                       = optional(string)
    secure_vm_disk_encryption_set_resource_id = optional(string)
    security_type                             = optional(string)
    source_resource_id                        = optional(string)
    source_uri                                = optional(string)
    storage_account_resource_id               = optional(string)
    tags                                      = optional(map(string), null)
    tier                                      = optional(string)
    trusted_launch_enabled                    = optional(bool)
    upload_size_bytes                         = optional(number, null)
    write_accelerator_enabled                 = optional(bool)

    encryption_settings = optional(list(object({
      disk_encryption_key_vault_secret_url  = optional(string)
      disk_encryption_key_vault_resource_id = optional(string)
      key_encryption_key_vault_secret_url   = optional(string)
      key_encryption_key_vault_resource_id  = optional(string)
    })), [])

    role_assignments = optional(map(object({
      role_definition_id_or_name             = string
      principal_id                           = string
      description                            = optional(string, null)
      skip_service_principal_aad_check       = optional(bool, false)
      condition                              = optional(string, null)
      condition_version                      = optional(string, null)
      delegated_managed_identity_resource_id = optional(string, null)
      principal_type                         = optional(string, null)
    })), {})
  }))
  default = {}
}

variable "dedicated_host_group_resource_id" {
  description = "(Optional) The Azure Resource ID of the dedicated host group where this virtual machine should run. Conflicts with dedicated_host_resource_id (dedicated_host_group_id on the azurerm provider)"
  type        = string
  default     = null
}

variable "dedicated_host_resource_id" {
  description = "(Optional) The Azure Resource ID of the dedicated host where this virtual machine should run. Conflicts with dedicated_host_group_resource_id (dedicated_host_group_id on the azurerm provider)"
  type        = string
  default     = null
}

variable "diagnostic_settings" {
  description = "This map object is used to define the diagnostic settings on the virtual machine.  This functionality does not implement the diagnostic settings extension, but instead can be used to configure sending the vm metrics to one of the standard targets.\n\n- <map_key> - unique key to define the map element\n  - name                                     = (required) - Name to use for the Diagnostic setting configuration.  Changing this creates a new resource\n  - log_categories_and_groups                = (Optional) - List of strings used to define log categories and groups. Currently not valid for the VM resource\n  - metric_categories                        = (Optional) - List of strings used to define metric categories. Currently only AllMetrics is valid\n  - log_analytics_destination_type           = (Optional) - Valid values are null, AzureDiagnostics, and Dedicated.  Defaults to null\n  - workspace_resource_id                    = (Optional) - The Log Analytics Workspace Azure Resource ID when sending logs or metrics to a Log Analytics Workspace\n  - storage_account_resource_id              = (Optional) - The Storage Account Azure Resource ID when sending logs or metrics to a Storage Account\n  - event_hub_authorization_rule_resource_id = (Optional) - The Event Hub Namespace Authorization Rule Resource ID when sending logs or metrics to an Event Hub Namespace\n  - event_hub_name                           = (Optional) - The Event Hub name when sending logs or metrics to an Event Hub\n  - marketplace_partner_resource_id          = (Optional) - The marketplace partner solution Azure Resource ID when sending logs or metrics to a partner integration\n\nExample Input:\n  diagnostic_settings = {\n    vm_diags = {\n      name                  = module.naming.monitor_diagnostic_setting.name_unique\n      workspace_resource_id = azurerm_log_analytics_workspace.this_workspace.id\n      metric_categories     = [\"AllMetrics\"]\n    }\n  }\n"
  type = map(object({
    name                                     = optional(string, null)
    log_categories                           = optional(set(string), [])
    log_groups                               = optional(set(string), [])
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

variable "disable_password_authentication" {
  description = "DEPRECATED:  This input has been moved to account_credentials.password_authentication_disabled and will be removed with the release of version v1.0.0. If true this value will disallow password authentication on linux vm's. This will require at least one public key to be configured. If using the option to auto generate passwords and keys, setting this value to false will cause a password to be generated an stored instead of an SSH key."
  type        = bool
  default     = true
}

variable "disk_controller_type" {
  description = "(Optional) - Specifies the Disk Controller Type used for this Virtual Machine.  Possible values are SCSI and NVME."
  type        = string
  default     = null
}

variable "edge_zone" {
  description = "(Optional) Specifies the Edge Zone within the Azure Region where this Virtual Machine should exist. Changing this forces a new Virtual Machine to be created."
  type        = string
  default     = null
}

variable "enable_automatic_updates" {
  description = "DEPRECATED: This input has been renamed to automatic_updates_enabled to align with the azurerm provider, which removed enable_automatic_updates in provider version 5.0. This input will be removed with the release of version v1.0.0. Specifies if Automatic Updates are Enabled for the Windows Virtual Machine. Changing this forces a new resource to be created. Defaults to true. If automatic_updates_enabled is also set, automatic_updates_enabled takes precedence."
  type        = bool
  default     = true
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "encryption_at_host_enabled" {
  description = "(Optional) Should all of the disks (including the temp disk) attached to this Virtual Machine be encrypted by enabling Encryption at Host? Azure only changes this setting on an existing Virtual Machine while it is deallocated, and this module does not deallocate machines, so switching an existing machine between true and false must be done while it is deallocated."
  type        = bool
  default     = true
}

variable "eviction_policy" {
  description = "(Optional) Specifies what should happen when the Virtual Machine is evicted for price reasons when using a Spot instance. Possible values are Deallocate and Delete. Changing this forces a new resource to be created. This value can only be set when priority is set to Spot"
  type        = string
  default     = null
}

variable "extensions" {
  description = "This map of objects is used to create additional azurerm_virtual_machine_extension resources, the argument descriptions could be found at [the document](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_machine_extension).\n\n- <map key> - Provide a custom key value to define each extension object\n  - name (Required) - Set a custom name on this value if you want the guest configuration extension to have a custom name\n  - publisher (Required) - Configure the publisher for the extension to be deployed. The Publisher and Type of Virtual Machine Extensions can be found using the Azure CLI, via: az vm extension image list --location westus -o table\n  - type (Required) - Configure the type value for the extension to be deployed.\n  - type_handler_version (Required) - The type handler version for the extension. A common value is 1.0.\n  - auto_upgrade_minor_version (Optional) - Set this to false to avoid automatic upgrades for minor versions on the extension.  Defaults to true\n  - automatic_upgrade_enabled (Optional) - Set this to false to avoid automatic upgrades for major versions on the extension.  Defaults to true\n  - deploy_sequence (Optional) - The sequence number in which the extension should be provisioned. This value allows for serialization of two extensions. Sequence numbers of 3 and higher are deployed in parallel after the first two serialized extensions. Defaults to 3 to be non-breaking for previous versions of the module.\n  - failure_suppression_enabled (Optional) - Should failures from the extension be suppressed? Possible values are true or false. Defaults to false. Operational failures such as not connecting to the VM will not be suppressed regardless of the failure_suppression_enabled value.\n  - settings (Optional) - The settings passed to the extension, these are specified as a JSON object in a string. Certain VM Extensions require that the keys in the settings block are case sensitive. If you're seeing unhelpful errors, please ensure the keys are consistent with how Azure is expecting them (for instance, for the JsonADDomainExtension extension, the keys are expected to be in TitleCase.)\n  - protected_settings (Optional) - The protected_settings passed to the extension, like settings, these are specified as a JSON object in a string. Certain VM Extensions require that the keys in the protected_settings block are case sensitive. If you're seeing unhelpful errors, please ensure the keys are consistent with how Azure is expecting them (for instance, for the JsonADDomainExtension extension, the keys are expected to be in TitleCase.)\n  - provision_after_extensions (Optional) - list of strings that specifies the collection of extension names after which this extension needs to be provisioned.\n  - protected_settings_from_key_vault (Optional) object for protected settings.  Cannot be used with protected_settings\n    - secret_url (Required) - The Secret URL of a Key Vault Certificate. This can be sourced from the secret_id field within the azurerm_key_vault_certificate Resource.\n    - source_vault_id (Required) - the Azure resource ID of the key vault holding the secret\n  - tags (Optional) - A mapping of tags to assign to the extension resource.\n  - timeouts (Optional): Timeouts for the extension resource.\n\n> Note: AzureRM versions 4.25 through 4.30 could return MismatchingNestedResourceSegments when updating the identity of a Linux VM that already had extensions installed. This provider regression was fixed in AzureRM 4.31 by [hashicorp/terraform-provider-azurerm#29717](https://github.com/hashicorp/terraform-provider-azurerm/pull/29717). This module requires AzureRM 4.42 or later and therefore includes the fix.\n\nExample Inputs:\n\nhcl\n# Microsoft Entra SSH login extension for Linux\nmanaged_identities = {\n  system_assigned = true\n}\nextensions = {\n  aad_ssh_login = {\n    name                       = \"AADSSHLoginForLinux\"\n    publisher                  = \"Microsoft.Azure.ActiveDirectory\"\n    type                       = \"AADSSHLoginForLinux\"\n    type_handler_version       = \"1.0\"\n    auto_upgrade_minor_version = true\n  }\n}\n\n#custom script extension example - linux\nextensions = {\n  custom_script_extension_linux = {\n    name = \"CustomScriptExtension\"\n    publisher = \"Microsoft.Azure.Extensions\"\n    type = \"CustomScript\"\n    type_handler_version = \"2.0\"\n    settings = <<SETTINGS\n      {\n        \"script\": \"<base 64 encoded script file>\"\n      }\n    SETTINGS\n  }\n}\n\n#custom script extension example - windows\nextensions = {\n  custom_script_extension_windows = {\n    name = \"CustomScriptExtension\"\n    publisher = \"Microsoft.Compute\"\n    type = \"CustomScriptExtension\"\n    type_handler_version = \"1.10\"\n    settings = <<SETTINGS\n      {\n        \"timestamp\":123456789\n      }\n    SETTINGS\n    protected_settings = <<PROTECTED_SETTINGS\n      {\n        \"commandToExecute\": \"myExecutionCommand\",\n        \"storageAccountName\": \"myStorageAccountName\",\n        \"storageAccountKey\": \"myStorageAccountKey\",\n        \"managedIdentity\" : {},\n        \"fileUris\": [\n            \"script location\"\n        ]\n      }\n    PROTECTED_SETTINGS\n  }\n}\n\n"
  type = map(object({
    name                        = string
    publisher                   = string
    type                        = string
    type_handler_version        = string
    auto_upgrade_minor_version  = optional(bool)
    automatic_upgrade_enabled   = optional(bool)
    deploy_sequence             = optional(number, 5)
    failure_suppression_enabled = optional(bool, false)
    settings                    = optional(string)
    protected_settings          = optional(string)
    provision_after_extensions  = optional(list(string), [])
    tags                        = optional(map(string), null)
    protected_settings_from_key_vault = optional(object({
      secret_url      = string
      source_vault_id = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      update = optional(string)
      read   = optional(string)
      })
    )
  }))
  default = {}
}

variable "extensions_time_budget" {
  description = "(Optional) Specifies the duration allocated for all extensions to start. The time duration should be between 15 minutes and 120 minutes (inclusive) and should be specified in ISO 8601 format. Defaults to 90 minutes (PT1H30M)."
  type        = string
  default     = "PT1H30M"
}

variable "gallery_applications" {
  description = "A list of gallery application objects with the following elements:\n\n- <map key> - Used to designate a unique instance for a gallery application.\n  - version_id (Required) Specifies the Gallery Application Version resource ID.\n  - configuration_blob_uri (Optional) Specifies the URI to an Azure Blob that will replace the default configuration for the package if provided.\n  - order (Optional) Specifies the order in which the packages have to be installed. Possible values are between 0 and 2,147,483,647.\n  - tag (Optional) Specifies a passthrough value for more generic context. This field can be any valid string value.\n\nExample Inputs:\n\nhcl\ngallery_applications = {\n  application_1 = {\n    version_id = \"/subscriptions/{subscriptionId}/resourceGroups/<resource group>/providers/Microsoft.Compute/galleries/{gallery name}/applications/{application name}/versions/{version}\"\n    order      = 1\n  }\n}\n\n"
  type = map(object({
    version_id             = string
    configuration_blob_uri = optional(string)
    order                  = optional(number, 0)
    tag                    = optional(string)
  }))
  default = {}
}

variable "generate_admin_password_or_ssh_key" {
  description = "DEPRECATED:  The logic behind this input has been moved to account_credentials. This input will be removed with the release of version v1.0.0. Set this value to true if the deployment should create a strong password for the admin user. If os_type is Linux, this will generate and store an SSH key as the default. However, setting disable_password_authentication to false will generate and store a password value instead of an ssh key."
  type        = bool
  default     = true
}

variable "generated_secrets_key_vault_secret_config" {
  description = "DEPRECATED:  The logic behind this input has been consolidated to account_credentials.key_vault_configuration to locate all credential related input into a single interface and help minimize configuration issues. This input will be removed with the release of version v1.0.0\nFor simplicity this module provides the option to use an auto-generated admin user password or SSH key.  That password or key is then stored in a key vault provided in the admin_credential_key_vault_resource_id input. This variable allows the user to override the configuration for the key vault secret which stores the generated password or ssh key. The object details are:\n\n- name - (Optional) - The name to use for the key vault secret that stores the auto-generated ssh key or password\n- expiration_date_length_in_days - (Optional) - This value sets the number of days from the installation date to set the key vault expiration value. It defaults to 45 days.  This value will not be overridden in subsequent runs. If you need to maintain this virtual machine resource for a long period, generate and/or use your own password or ssh key.\n- content_type - (Optional) - This value sets the secret content type.  Defaults to text/plain\n- not_before_date - (Optional) - The UTC datetime (Y-m-d'T'H:M:S'Z) date before which this key is not valid.  Defaults to null.\n- tags - (Optional) - Specific tags to assign to this secret resource\n"
  type = object({
    key_vault_resource_id          = string
    name                           = optional(string, null)
    expiration_date_length_in_days = optional(number, 45)
    content_type                   = optional(string, "text/plain")
    not_before_date                = optional(string, null)
    tags                           = optional(map(string), {})
  })
  default = null
}

variable "hotpatching_enabled" {
  description = "(Optional) Should the VM be patched without requiring a reboot? Possible values are true or false. Defaults to false. For more information about hot patching please see the [product documentation](https://docs.microsoft.com/azure/automanage/automanage-hotpatch). Hotpatching can only be enabled if the patch_mode is set to AutomaticByPlatform, the provision_vm_agent is set to true, your source_image_reference references a hotpatching enabled image, and the VM's size is set to a [Azure generation 2](https://docs.microsoft.com/azure/virtual-machines/generation-2#generation-2-vm-sizes) VM. An example of how to correctly configure a Windows Virtual Machine to use the hotpatching_enabled field can be found in the [./examples/virtual-machines/windows/hotpatching-enabled](https://github.com/hashicorp/terraform-provider-azurerm/tree/main/examples/virtual-machines/windows/hotpatching-enabled) directory within the GitHub Repository."
  type        = bool
  default     = false
}

variable "ignore_body_changes" {
  description = "Body-relative paths whose changes the AzAPI provider ignores, per resource. Paths use dot notation,\nfor example properties.maintenanceConfigurationId. Individual list items cannot be targeted;\nignore the whole list property instead.\n\nConfiguration changes at an ignored path are not sent to Azure until that path is removed from the\nlist. Because the value is held in provider-private state, a change takes effect only after an\napply.\n\n- maintenance_configuration_assignments - Ignored body paths for the maintenance configuration assignments.\n- authorization_locks - Ignored body paths for the management locks.\n- authorization_role_assignments - Ignored body paths for the role assignments.\n- insights_diagnostic_settings - Ignored body paths for the diagnostic settings.\n- network_network_interfaces - Ignored body paths for the network interfaces.\n- network_public_ip_addresses - Ignored body paths for the public IP addresses.\n- compute_disks - Ignored body paths for the data disks.\n- compute_virtual_machines - Ignored body paths for the virtual machine.\n- devtestlab_schedules - Ignored body paths for the auto-shutdown schedule.\n- recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems - Paths passed to the backup submodule.\n- recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems.recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems - Ignored body paths for the backup protected item.\n- compute_virtual_machines_extensions - Paths passed to the extension submodule.\n- compute_virtual_machines_extensions.compute_virtual_machines_extensions - Ignored body paths for the virtual machine extensions.\n- compute_virtual_machines_run_commands - Paths passed to the run command submodule.\n- compute_virtual_machines_run_commands.compute_virtual_machines_run_commands - Ignored body paths for the virtual machine run commands.\n"
  type = object({
    maintenance_configuration_assignments = optional(list(string), [])
    authorization_locks                   = optional(list(string), [])
    authorization_role_assignments        = optional(list(string), [])
    insights_diagnostic_settings          = optional(list(string), [])
    network_network_interfaces            = optional(list(string), [])
    network_public_ip_addresses           = optional(list(string), [])
    compute_disks                         = optional(list(string), [])
    compute_virtual_machines              = optional(list(string), [])
    devtestlab_schedules                  = optional(list(string), [])

    recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems = optional(object({
      recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems = optional(list(string), [])
    }), {})

    compute_virtual_machines_extensions = optional(object({
      compute_virtual_machines_extensions = optional(list(string), [])
    }), {})

    compute_virtual_machines_run_commands = optional(object({
      compute_virtual_machines_run_commands = optional(list(string), [])
    }), {})
  })
  default = {}
}

variable "license_type" {
  description = "(Optional) For Linux virtual machine specifies the BYOL Type for this Virtual Machine, possible values are RHEL_BYOS and SLES_BYOS. For Windows virtual machine specifies the type of on-premise license (also known as [Azure Hybrid Use Benefit](https://docs.microsoft.com/windows-server/get-started/azure-hybrid-benefit)) which should be used for this Virtual Machine, possible values are None, Windows_Client and Windows_Server."
  type        = string
  default     = null
}

variable "location" {
  description = "The Azure region where this and supporting resources should be deployed."
  type        = string
  default     = ""
}

variable "lock" {
  description = "\"The lock configuration to apply to this virtual machine and all of it's child resources. The following properties are specified.\n\n- kind - (Required) - The type of the lock.  Possible values are CanNotDelete and ReadOnly.\n- name - (Optional) - The name of the lock.  If not specified, a name will be generated based on the kind value. Changing this forces the creation of a new resource.\n\nExample Inputs:\nhcl\nlock = {\n  name = \"lock-{resourcename}\" # optional\n  type = \"CanNotDelete\"\n}\n\n"
  type = object({
    name = optional(string, null)
    kind = string
  })
  default = null
}

variable "maintenance_configuration_resource_ids" {
  description = "A map of maintenance configuration Id(s) to apply to this virtual machine. Using a map to avoid any issues with known before apply. The key value is arbitrary as it is only used as the index for terraform.\n\nExample Input:\nhcl\n{\n  config_1 = \"<maintenance configuration Azure resource id>\"\n}\n\n"
  type        = map(string)
  default     = {}
}

variable "managed_identities" {
  description = "An object that sets the managed identity configuration for the virtual machine being deployed. Be aware that capabilities such as the Azure Monitor Agent and Role Assignments require that a managed identity has been configured. The AADSSHLoginForLinux extension requires system_assigned = true.\n\n- system_assigned            = (Optional) Specifies whether the System Assigned Managed Identity should be enabled.  Defaults to false.\n- user_assigned_resource_ids = (Optional) Specifies a set of User Assigned Managed Identity IDs to be assigned to this Virtual Machine.\n\nExample Inputs:\nhcl\n#default system managed identity\nmanaged_identities = {\n  system_assigned = true\n}\n#user assigned managed identity only\nmanaged_identities           = {\n  user_assigned_resource_ids = [\"<azure resource ID of a user assigned managed identity>\"]\n}\n#user assigned and system assigned managed identities\nmanaged_identities  = {\n  system_assigned            = true\n  user_assigned_resource_ids = [\"<azure resource ID of a user assigned managed identity>\"]\n}\n\n"
  type = object({
    system_assigned            = optional(bool, false)
    user_assigned_resource_ids = optional(set(string), [])
  })
  default = {}
}

variable "max_bid_price" {
  description = "(Optional) The maximum price you're willing to pay for this Virtual Machine, in US Dollars; which must be greater than the current spot price. If this bid price falls below the current spot price the Virtual Machine will be evicted using the eviction_policy. Defaults to -1, which means that the Virtual Machine should not be evicted for price reasons. This can only be configured when priority is set to Spot."
  type        = number
  default     = -1
}

variable "name" {
  description = "The name to use when creating the virtual machine."
  type        = string
  default     = ""
}

variable "network_interfaces" {
  description = "A map of objects representing each network virtual machine network interface\n\n- <map key> - Use a custom map key to define each network interface\n  - name = (Required) The name of the Network Interface. Changing this forces a new resource to be created.\n  - ip_configurations - A required map of objects defining each interfaces IP configurations\n    - <map key> - Use a custom map key to define each ip configuration\n      - name                                                        = (Required) - A name used for this IP Configuration.\n      - app_gateway_backend_pools                                   = (Optional) - A map defining app gateway backend pool(s) this IP configuration should be associated to.\n        - <map key> - Use a custom map key to define each app gateway backend pool association.  This is done to handle issues with certain details not being known until after apply.\n          - app_gateway_backend_pool_resource_id                    = (Required) - The full Azure resource ID of an Application Gateway backend pool to associate with this IP configuration. The backend pool can be in another subscription; the deployment identity must have the cross-subscription permissions required by Azure, and the gateway and backend networks must have supported connectivity. A provider alias used to read or create the Application Gateway remains in the root configuration and is not passed to this module.\n      - create_public_ip_address                                    = (Optional) - Select true here to have the module create the public IP address for this IP Configuration\n      - gateway_load_balancer_frontend_ip_configuration_resource_id = (Optional) - The Frontend IP Configuration Azure Resource ID of a Gateway SKU Load Balancer.)\n      - is_primary_ipconfiguration                                  = (Optional) - Is this the Primary IP Configuration? Must be true for the first ip_configuration when multiple are specified.\n      - load_balancer_backend_pools                                 = (Optional) - A map defining load balancer backend pool(s) this IP configuration should be associated to.\n        - <map key> - Use a custom map key to define each load balancer backend pool association.  This is done to handle issues with certain details not being known until after apply.\n          - load_balancer_backend_pool_resource_id                  = (Required) - A Load Balancer backend pool Azure Resource ID can be entered to join this ip configuration to a load balancer backend pool.\n      - load_balancer_nat_rules                                     = (Optional) - A map defining load balancer NAT rule(s) that this IP Configuration should be associated to.\n        - <map key> - Use a custom map key to define each load balancer NAT Rule association.  This is done to handle issues with certain details not being known until after apply.\n          - load_balancer_nat_rule_resource_id                        = (Optional) - A Load Balancer Nat Rule Azure Resource ID can be entered to associate this ip configuration to a load balancer NAT rule.\n      - private_ip_address                                          = (Optional) - The Static IP Address which should be used. Configured when private_ip_address_allocation is set to Static\n      - private_ip_address_allocation                               = (Optional) - The allocation method used for the Private IP Address. Possible values are Dynamic and Static. Dynamic means \"An IP is automatically assigned during creation of this Network Interface\" and is the default; Static means \"User supplied IP address will be used\"\n      - private_ip_address_version                                  = (Optional) - The IP Version to use. Possible values are IPv4 or IPv6. Defaults to IPv4.\n      - private_ip_subnet_resource_id                               = (Optional) - The Azure Resource ID of the Subnet where this Network Interface should be located in.\n      - public_ip_address_resource_id                               = (Optional) - Reference to a Public IP Address resource ID to associate with this NIC\n  - accelerated_networking_enabled                                  = (Optional) - Should Accelerated Networking be enabled? Defaults to false. Only certain Virtual Machine sizes are supported for Accelerated Networking. To use Accelerated Networking in an Availability Set, the Availability Set must be deployed onto an Accelerated Networking enabled cluster.\n  - application_security_groups                                     = (Optional) - A map defining the Application Security Group(s) that this network interface should be a part of.\n    - <map key> - Use a custom map key to define each Application Security Group association.  This is done to handle issues with certain details not being known until after apply.\n      - application_security_group_resource_id                     = (Required) - The Application Security Group (ASG) Azure Resource ID for this Network Interface to be associated to.\n  - diagnostic_settings                                             = (Optional) - A map of objects defining the network interface resource diagnostic settings\n    - <map key> - Use a custom map key to define each diagnostic setting configuration\n      - name                                     = (required) - Name to use for the Diagnostic setting configuration.  Changing this creates a new resource\n      - event_hub_authorization_rule_resource_id = (Optional) - The Event Hub Namespace Authorization Rule Resource ID when sending logs or metrics to an Event Hub Namespace\n      - event_hub_name                           = (Optional) - The Event Hub name when sending logs or metrics to an Event Hub\n      - log_analytics_destination_type           = (Optional) - Valid values are null, AzureDiagnostics, and Dedicated.  Defaults to null\n      - log_categories_and_groups                = (Optional) - List of strings used to define log categories and groups. Currently not valid for the VM resource\n      - marketplace_partner_resource_id          = (Optional) - The marketplace partner solution Azure Resource ID when sending logs or metrics to a partner integration\n      - metric_categories                        = (Optional) - List of strings used to define metric categories. Currently only AllMetrics is valid\n      - storage_account_resource_id              = (Optional) - The Storage Account Azure Resource ID when sending logs or metrics to a Storage Account\n      - workspace_resource_id                    = (Optional) - The Log Analytics Workspace Azure Resource ID when sending logs or metrics to a Log Analytics Workspace\n  - dns_servers                                                     = (Optional) - A list of IP Addresses defining the DNS Servers which should be used for this Network Interface.\n  - inherit_tags                                                    = (Optional) - Defaults to true.  Set this to false if only the tags defined on this resource should be applied. This is potential future functionality and is currently ignored.\n  - internal_dns_name_label                                         = (Optional) - The (relative) DNS Name used for internal communications between Virtual Machines in the same Virtual Network.\n  - ip_forwarding_enabled                                           = (Optional) - Should IP Forwarding be enabled? Defaults to false\n  - lock_level                                                      = (Optional) - Set this value to override the resource level lock value.  Possible values are None, CanNotDelete, and ReadOnly.\n  - lock_name                                                       = (Optional) - The name for the lock on this nic\n  - network_security_groups                                         = (Optional) - A map describing Network Security Group(s) that this Network Interface should be associated to.\n    - <map key> - Use a custom map key to define each network security group association.  This is done to handle issues with certain details not being known until after apply.\n      - network_security_group_resource_id = (Optional) - The Network Security Group (NSG) Azure Resource ID used to associate this Network Interface to the NSG.\n  - resource_group_name (Optional) - Specify a resource group name if the network interface should be created in a separate resource group from the virtual machine\n  - role_assignments = An optional map of objects defining role assignments on the individual network configuration resource\n    - <map key> - Use a custom map key to define each role assignment configuration\n      - assign_to_child_public_ip_addresses        = (Optional) - Set this to true if the assignment should also apply to any children public IP addresses.\n      - condition                                  = (Optional) - The condition that limits the resources that the role can be assigned to. Changing this forces a new resource to be created.\n      - condition_version                          = (Optional) - The version of the condition. Possible values are 1.0 or 2.0. Changing this forces a new resource to be created.\n      - delegated_managed_identity_resource_id     = (Optional) - The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created.\n      - description                                = (Optional) - The description for this Role Assignment. Changing this forces a new resource to be created.\n      - principal_id                               = (optional) - The ID of the Principal (User, Group or Service Principal) to assign the Role Definition to. Changing this forces a new resource to be created.\n      - role_definition_id_or_name                 = (Optional) - The Scoped-ID of the Role Definition or the built-in role name. Changing this forces a new resource to be created. Conflicts with role_definition_name\n      - skip_service_principal_aad_check           = (Optional) - If the principal_id is a newly provisioned Service Principal set this value to true to skip the Azure Active Directory check which may fail due to replication lag. This argument is only valid if the principal_id is a Service Principal identity. Defaults to true.\n      - principal_type                             = (Optional) - The type of the principal_id. Possible values are User, Group and ServicePrincipal. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.\n  - tags                           = (Optional) - A mapping of tags to assign to the resource.\n\n> Note: There is no per network interface delete_option input because the azurerm provider does not expose networkProfile.networkInterfaces[].deleteOption; network_interface_ids on the virtual machine resource is a plain list of IDs. This module creates each network interface as its own azapi_resource resource, so terraform destroy deletes them along with the virtual machine and they are not orphaned. That setting only affects deletions performed outside Terraform.\n\nExample Inputs:\n\nhcl\n#Simple private IP single NIC with IPV4 private address\nnetwork_interfaces = {\n  network_interface_1 = {\n    name = \"testnic1\"\n    ip_configurations = {\n      ip_configuration_1 = {\n        name                          = \"testnic1-ipconfig1\"\n        private_ip_subnet_resource_id = azurerm_subnet.this_subnet_1.id\n      }\n    }\n  }\n}\n\n#Simple NIC with private and public IP address\nnetwork_interfaces = {\n  network_interface_1 = {\n    name = \"testnic1\"\n    ip_configurations = {\n      ip_configuration_1 = {\n        name                          = \"testnic1-ipconfig1\"\n        private_ip_subnet_resource_id = azurerm_subnet.this_subnet_1.id\n        create_public_ip_address      = true\n        public_ip_address_name        = \"vm1-testnic1-publicip1\"\n      }\n    }\n  }\n}\n\n"
  type = map(object({
    name = string
    ip_configurations = map(object({
      name = string
      app_gateway_backend_pools = optional(map(object({
        app_gateway_backend_pool_resource_id = string
      })), {})
      create_public_ip_address                                    = optional(bool, false)
      gateway_load_balancer_frontend_ip_configuration_resource_id = optional(string)
      is_primary_ipconfiguration                                  = optional(bool, true)
      load_balancer_backend_pools = optional(map(object({
        load_balancer_backend_pool_resource_id = string
      })), {})
      load_balancer_nat_rules = optional(map(object({
        load_balancer_nat_rule_resource_id = string
      })), {})
      private_ip_address            = optional(string)
      private_ip_address_allocation = optional(string, "Dynamic")
      private_ip_address_version    = optional(string, "IPv4")
      private_ip_subnet_resource_id = optional(string)
      public_ip_address_lock_name   = optional(string)
      public_ip_address_name        = optional(string)
      public_ip_address_resource_id = optional(string)
    }))
    accelerated_networking_enabled = optional(bool, false)
    application_security_groups = optional(map(object({
      application_security_group_resource_id = string
    })), {})
    diagnostic_settings = optional(map(object({
      name                                     = optional(string, null)
      log_categories                           = optional(set(string), [])
      log_groups                               = optional(set(string), [])
      metric_categories                        = optional(set(string), ["AllMetrics"])
      log_analytics_destination_type           = optional(string, null)
      workspace_resource_id                    = optional(string, null)
      storage_account_resource_id              = optional(string, null)
      event_hub_authorization_rule_resource_id = optional(string, null)
      event_hub_name                           = optional(string, null)
      marketplace_partner_resource_id          = optional(string, null)
    })), {})
    dns_servers             = optional(list(string))
    inherit_tags            = optional(bool, true)
    internal_dns_name_label = optional(string)
    ip_forwarding_enabled   = optional(bool, false)
    is_primary              = optional(bool, false)
    lock_level              = optional(string)
    lock_name               = optional(string)
    network_security_groups = optional(map(object({
      network_security_group_resource_id = string
    })), {})
    resource_group_name = optional(string)
    role_assignments = optional(map(object({
      principal_id                           = string
      role_definition_id_or_name             = string
      assign_to_child_public_ip_addresses    = optional(bool, true)
      condition                              = optional(string, null)
      condition_version                      = optional(string, null)
      delegated_managed_identity_resource_id = optional(string, null)
      description                            = optional(string, null)
      skip_service_principal_aad_check       = optional(bool, false)
      principal_type                         = optional(string, null)
    })), {})
    tags = optional(map(string), null)
  }))
  default = { "ipconfig_1" : { "accelerated_networking_enabled" : true, "dns_servers" : null, "internal_dns_name_label" : null, "ip_configurations" : { "ip_config_1" : { "gateway_load_balancer_frontend_ip_configuration_resource_id" : null, "is_primary_ipconfiguration" : true, "name" : "ipv4-ipconfig", "private_ip_address" : null, "private_ip_address_allocation" : "Dynamic", "private_ip_address_version" : "IPv4", "private_ip_subnet_resource_id" : null, "public_ip_address_resource_id" : null } }, "ip_forwarding_enabled" : false, "name" : "default-ipv4-ipconfig", "tags" : null } }
}

variable "os_disk" {
  description = "Required configuration values for the OS disk on the virtual machine.\n\n- caching                          = (Required) - The type of caching which should be used for the internal OS disk.  Possible values are None, ReadOnly, and ReadWrite.\n- storage_account_type             = (Required) - The Type of Storage Account which should back this the Internal OS Disk. Possible values are Standard_LRS, Premium_LRS, Premium_LRS, StandardSSD_ZRS and Premium_ZRS. Changing this forces a new resource to be created\n- delete_option                    = (Optional) - What Azure does with the OS Disk when the virtual machine is deleted. Possible values are Delete and Detach. When unset, an OS Disk created from an image is deleted with the virtual machine and a disk attached with os_managed_disk_id is kept. Azure applies this setting to every deletion of the virtual machine, including deletions outside Terraform. Changing it updates the virtual machine in place.\n- disk_access_resource_id          = (Optional) - The Azure Resource ID of the Disk Access resource to use for private endpoint connectivity to this OS Disk. Only supported when network_access_policy is set to AllowPrivate. Applied to the OS Disk after the virtual machine has been created.\n- disk_encryption_set_id           = (Optional) - The Azure Resource ID of the Disk Encryption Set which should be used to Encrypt this OS Disk. Conflicts with secure_vm_disk_encryption_set_id. The Disk Encryption Set must have the Reader Role Assignment scoped on the Key Vault - in addition to an Access Policy to the Key Vault\n- disk_size_gb                     = (Optional) - The Size of the Internal OS Disk in GB, if you wish to vary from the size used in the image this Virtual Machine is sourced from.\n- lock_level                       = (Optional) - Set this value to apply a resource lock to the OS Disk. Possible values are CanNotDelete and ReadOnly. Unlike the resource level lock variable, this value is not inherited and must be set explicitly. Note that a CanNotDelete lock on the OS Disk will block deletion of the virtual machine, and a ReadOnly lock will additionally block operations such as resizing the disk, until the lock is removed.\n- lock_name                        = (Optional) - The name for the lock on the OS Disk. If not specified, a name is generated from the virtual machine name.\n- name                             = (Optional) - The name which should be used for the Internal OS Disk. Changing this forces a new resource to be created.\n- network_access_policy            = (Optional) - Policy for accessing the OS Disk via network. Possible values are AllowAll, AllowPrivate, and DenyAll. Leave unset to keep the Azure default (AllowAll). Applied to the OS Disk after the virtual machine has been created.\n- public_network_access_enabled    = (Optional) - Should it be allowed to access the OS Disk via the public network? Leave unset to keep the Azure default (true). Set to false to disable public network access on the OS Disk. Applied to the OS Disk after the virtual machine has been created.\n- secure_vm_disk_encryption_set_id = (Optional) - The Azure Resource ID of the Disk Encryption Set which should be used to Encrypt this OS Disk when the Virtual Machine is a Confidential VM. Conflicts with disk_encryption_set_id. Changing this forces a new resource to be created.\n- security_encryption_type         = (Optional) - Encryption Type when the Virtual Machine is a Confidential VM. Possible values are VMGuestStateOnly and DiskWithVMGuestState. Changing this forces a new resource to be created. vtpm_enabled must be set to true when security_encryption_type is specified. encryption_at_host_enabled cannot be set to true when security_encryption_type is set to DiskWithVMGuestState\n- write_accelerator_enabled        = (Optional) - Should Write Accelerator be Enabled for this OS Disk? Defaults to false. This requires that the storage_account_type is set to Premium_LRS and that caching is set to None\n- diff_disk_settings - An optional object defining the diff disk settings\n  - option    = (Required) - Specifies the Ephemeral Disk Settings for the OS Disk. At this time the only possible value is Local. Changing this forces a new resource to be created.\n  - placement = (Optional) - Specifies where to store the Ephemeral Disk. Possible values are CacheDisk and ResourceDisk. Defaults to CacheDisk. Changing this forces a new resource to be created.\n\n> Note: The azurerm provider's os_disk block does not expose the disk network access settings, so public_network_access_enabled, network_access_policy, and disk_access_resource_id are applied to the OS Disk with an azapi_update_resource after the virtual machine has been created. Removing these values from the configuration later removes the update resource from state but does not revert the settings on the disk in Azure - set them back to their previous values explicitly instead.\n\n> Note: The delete_os_disk_on_deletion setting in the azurerm provider features block no longer affects this module. Use delete_option instead. If you set delete_os_disk_on_deletion = false to keep the OS Disk, set delete_option = \"Detach\" before upgrading. Data disks, network interfaces, and public IP addresses are managed as their own resources by this module and are destroyed normally, so delete_option does not affect them.\n\nExample Inputs:\n\nhcl\n#basic example:\nos_disk = {\n  caching              = \"ReadWrite\"\n  storage_account_type = \"Premium_LRS\"\n}\n\n#increased disk size and write acceleration example\nos_disk = {\n  name                      = \"sample os disk\"\n  caching                   = \"None\"\n  storage_account_type      = \"Premium_LRS\"\n  disk_size_gb              = 128\n  write_accelerator_enabled = true\n}\n\n#disable public network access on the OS disk\nos_disk = {\n  caching                       = \"ReadWrite\"\n  storage_account_type          = \"Premium_LRS\"\n  public_network_access_enabled = false\n  network_access_policy         = \"DenyAll\"\n}\n\n#restrict the OS disk to private access via a disk access resource\nos_disk = {\n  caching                       = \"ReadWrite\"\n  storage_account_type          = \"Premium_LRS\"\n  public_network_access_enabled = false\n  network_access_policy         = \"AllowPrivate\"\n  disk_access_resource_id       = azurerm_disk_access.this.id\n}\n\n#protect the os disk from deletion with a resource lock\nos_disk = {\n  caching              = \"ReadWrite\"\n  storage_account_type = \"Premium_LRS\"\n  lock_level           = \"CanNotDelete\"\n}\n\n#keep the os disk when the virtual machine is deleted\nos_disk = {\n  caching              = \"ReadWrite\"\n  storage_account_type = \"Premium_LRS\"\n  delete_option        = \"Detach\"\n}\n\n"
  type = object({
    caching                          = string
    storage_account_type             = string
    delete_option                    = optional(string)
    disk_access_resource_id          = optional(string)
    disk_encryption_set_id           = optional(string)
    disk_size_gb                     = optional(number)
    lock_level                       = optional(string, null)
    lock_name                        = optional(string, null)
    name                             = optional(string)
    network_access_policy            = optional(string)
    public_network_access_enabled    = optional(bool)
    secure_vm_disk_encryption_set_id = optional(string)
    security_encryption_type         = optional(string)
    write_accelerator_enabled        = optional(bool, false)
    diff_disk_settings = optional(object({
      option    = string
      placement = optional(string, "CacheDisk")
    }), null)
  })
  default = { "caching" : "ReadWrite", "storage_account_type" : "Premium_LRS" }
}

variable "os_disk_attach_mode" {
  description = "(Optional) Set to true when using os_managed_disk_id to attach an existing managed disk as the OS disk (Attach mode).\n\nThis variable must be set explicitly because Terraform cannot determine os_managed_disk_id != null at plan time when the\ndisk ID comes from a computed resource attribute (e.g., azurerm_managed_disk.example.id). Setting this to true ensures\nthat credential generation, Key Vault secret creation, and other OS profile settings are correctly skipped during planning.\n\n> Note: Always set os_disk_attach_mode = true when setting os_managed_disk_id.\n\nExample Inputs:\n\nhcl\nos_disk_attach_mode = true\nos_managed_disk_id  = azurerm_managed_disk.restored_os_disk.id\n\n"
  type        = bool
  default     = false
}

variable "os_managed_disk_id" {
  description = "(Optional) The ID of an existing Managed Disk which should be attached as the OS Disk of this Virtual Machine. Changing this forces a new resource to be created.\n\nWhen set, source_image_resource_id and source_image_reference must not be used, and the module will not manage OS profile settings\n(admin credentials, computer name, custom data, patching configuration, etc.) since the OS is pre-configured on the existing disk.\n\n> Note: This is mutually exclusive with source_image_resource_id and source_image_reference. Only one source for the OS disk can be specified.\n> Note: Always set os_disk_attach_mode = true when using this variable.\n\nExample Inputs:\n\nhcl\nos_disk_attach_mode = true\nos_managed_disk_id  = \"/subscriptions/{subscription_id}/resourceGroups/{rg_name}/providers/Microsoft.Compute/disks/{disk_name}\"\n\n"
  type        = string
  default     = null
}

variable "os_type" {
  description = "The base OS type of the vm to be built.  Valid answers are Windows or Linux"
  type        = string
  default     = "Windows"
}

variable "parent_id" {
  description = "The fully-qualified ARM resource ID of the resource group the network interfaces and public IP\naddresses are deployed into, for example\n/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}.\n\nWhen omitted, the subscription is derived from the first private_ip_subnet_resource_id supplied\non any IP configuration. Azure requires a network interface and its subnet to share a subscription,\nso the derived value is correct wherever a subnet is supplied. The resource group name continues to\ncome from resource_group_name, or from a network interface's own resource_group_name.\n\nThis value **must be known at plan time**. An unknown value causes AzAPI to replace the resource\nrather than update it in place, which for an existing network interface means a destroy and\nrecreate. Deriving from the subnet is only unknown while that subnet is itself being created or\nreplaced. Set this input explicitly if you ever replace the subnet underneath an existing virtual\nmachine, so the interface is not dragged into the replacement.\n\nAt least one of parent_id or a private_ip_subnet_resource_id must be supplied.\n"
  type        = string
  default     = null
}

variable "patch_assessment_mode" {
  description = "(Optional) Specifies the mode of VM Guest Patching for the Virtual Machine. Possible values are AutomaticByPlatform or ImageDefault. Defaults to ImageDefault."
  type        = string
  default     = "ImageDefault"
}

variable "patch_mode" {
  description = "(Optional) Specifies the mode of in-guest patching to this Linux Virtual Machine. Possible values are AutomaticByPlatform and ImageDefault. Defaults to ImageDefault. For more information on patch modes please see the [product documentation](https://docs.microsoft.com/azure/virtual-machines/automatic-vm-guest-patching#patch-orchestration-modes)."
  type        = string
  default     = null
}

variable "plan" {
  description = "An object variable that defines the Marketplace image this virtual machine should be created from. If you use the plan block with one of Microsoft's marketplace images (e.g. publisher = \"MicrosoftWindowsServer\"). This may prevent the purchase of the offer. An example Azure API error: The Offer: 'WindowsServer' cannot be purchased by subscription: '12345678-12234-5678-9012-123456789012' as it is not to be sold in market: 'US'. Please choose a subscription which is associated with a different market.\n\n- name      = (Required) Specifies the Name of the Marketplace Image this Virtual Machine should be created from. Changing this forces a new resource to be created.\n- product   = (Required) Specifies the Product of the Marketplace Image this Virtual Machine should be created from. Changing this forces a new resource to be created.\n- publisher = (Required) Specifies the Publisher of the Marketplace Image this Virtual Machine should be created from. Changing this forces a new resource to be created.\n\n\nExample Input:\n\nhcl\nplan = {\n  name      = \"17_04_02-payg-essentials\"\n  product   = \"cisco-8000v\"\n  publisher = \"cisco\"\n}\n\n"
  type = object({
    name      = string
    product   = string
    publisher = string
  })
  default = null
}

variable "platform_fault_domain" {
  description = "(Optional) Specifies the Platform Fault Domain in which this Virtual Machine should be created. Defaults to null, which means this will be automatically assigned to a fault domain that best maintains balance across the available fault domains. virtual_machine_scale_set_id is required with it. Changing this forces new Virtual Machine to be created."
  type        = number
  default     = null
}

variable "priority" {
  description = "(Optional) Specifies the priority of this Virtual Machine. Possible values are Regular and Spot. Defaults to Regular. Changing this forces a new resource to be created."
  type        = string
  default     = "Regular"
}

variable "provision_vm_agent" {
  description = "(Optional) Should the Azure VM Agent be provisioned on this Virtual Machine? Defaults to true. Changing this forces a new resource to be created. If provision_vm_agent is set to false then allow_extension_operations must also be set to false."
  type        = bool
  default     = true
}

variable "proximity_placement_group_resource_id" {
  description = "(Optional) The ID of the Proximity Placement Group which the Virtual Machine should be assigned to. Conflicts with capacity_reservation_group_resource_id."
  type        = string
  default     = null
}

variable "public_ip_configuration_details" {
  description = "This object describes the public IP configuration when creating VM's with a public IP.  If creating more than one public IP, then these values will be used for all public IPs.\n\n- allocation_method       = (Required) - Defines the allocation method for this IP address. Possible values are Static or Dynamic.\n- ddos_protection_mode    = (Optional) - The DDoS protection mode of the public IP. Possible values are Disabled, Enabled, and VirtualNetworkInherited. Defaults to VirtualNetworkInherited.\n- ddos_protection_plan_id = (Optional) - The ID of DDoS protection plan associated with the public IP. ddos_protection_plan_id can only be set when ddos_protection_mode is Enabled\n- domain_name_label       = (Optional) - Label for the Domain Name. Will be used to make up the FQDN. If a domain name label is specified, an A DNS record is created for the public IP in the Microsoft Azure DNS system.\n- idle_timeout_in_minutes = (Optional) - Specifies the timeout for the TCP idle connection. The value can be set between 4 and 30 minutes.\n- inherit_tags            = (Optional) - Defaults to false.  Set this to false if only the tags defined on this resource should be applied. - Future functionality leaving in.\n- ip_version              = (Optional) - The IP Version to use, IPv6 or IPv4. Changing this forces a new resource to be created. Only static IP address allocation is supported for IPv6.\n- lock_level              = (Optional) - Set this value to override the resource level lock value.  Possible values are None, CanNotDelete, and ReadOnly.\n- sku                     = (Optional) - The SKU of the Public IP. Accepted values are Basic and Standard. Defaults to Standard to support zones by default. Changing this forces a new resource to be created. When sku_tier is set to Global, sku must be set to Standard.\n- sku_tier                = (Optional) - The SKU tier of the Public IP. Accepted values are Global and Regional. Defaults to Regional\n- tags                    = (Optional) - A mapping of tags to assign to the resource.\n- zones                   = (Optional) - A set of availability zones to assign the public IP to. Configured to use all zones by default. Not all regions support 3 zones. Change this if fewer than 3 zones are available in the target region. Changing this forces a new resource to be created.\n\n  Example Inputs:\n\nhcl\n#Standard Regional IPV4 Public IP address configuration\npublic_ip_configuration_details = {\n  allocation_method       = \"Static\"\n  ddos_protection_mode    = \"VirtualNetworkInherited\"\n  idle_timeout_in_minutes = 30\n  ip_version              = \"IPv4\"\n  sku_tier                = \"Regional\"\n  sku                     = \"Standard\"\n}\n\n"
  type = object({
    allocation_method       = optional(string, "Static")
    ddos_protection_mode    = optional(string, "VirtualNetworkInherited")
    ddos_protection_plan_id = optional(string)
    domain_name_label       = optional(string)
    idle_timeout_in_minutes = optional(number, 30)
    inherit_tags            = optional(bool, false)
    ip_version              = optional(string, "IPv4")
    lock_level              = optional(string, null)
    sku                     = optional(string, "Standard")
    sku_tier                = optional(string, "Regional")
    tags                    = optional(map(string), null)
    zones                   = optional(set(string), ["1", "2", "3"])
  })
  default = { "allocation_method" : "Static", "ddos_protection_mode" : "VirtualNetworkInherited", "idle_timeout_in_minutes" : 30, "ip_version" : "IPv4", "sku" : "Standard", "sku_tier" : "Regional" }
}

variable "reboot_setting" {
  description = "(Optional) Specifies the reboot setting for platform scheduled patching. Possible values are Always, IfRequired and Never. can only be set when patch_mode is set to AutomaticByPlatform"
  type        = string
  default     = null
}

variable "resource_group_name" {
  description = "The resource group name of the resource group where the vm resources will be deployed."
  type        = string
  default     = ""
}

variable "resource_types" {
  description = "Override the AzAPI <provider>/<resource>@<api-version> strings used by this module. Each key\ndefaults to a tested value; supply only the keys you want to override. Useful when targeting a\nsovereign cloud with older API versions, or when opting into a newer preview API.\n\n- maintenance_configuration_assignments - Maintenance configuration assignments applied to the virtual machine.\n- compute_disks - The managed disk type used when updating the OS disk network access settings.\n- compute_virtual_machines - The virtual machine.\n- authorization_locks - Management locks applied to the virtual machine and its child resources.\n- authorization_role_assignments - Role assignments applied to the virtual machine and its child resources.\n- insights_diagnostic_settings - Diagnostic settings applied to the virtual machine and its OS disk.\n- network_network_interfaces - The network interfaces created for the virtual machine.\n- network_public_ip_addresses - The public IP addresses created for the virtual machine's IP configurations.\n- devtestlab_schedules - The auto-shutdown schedule applied to the virtual machine.\n- keyvault_vaults_secrets - The generated credential secrets. This is a Key Vault data plane API version, not an ARM API version.\n- recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems - Resource-type overrides passed to the backup submodule.\n- recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems.recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems - The backup protected item.\n- compute_virtual_machines_extensions - Resource-type overrides passed to the extension submodule.\n- compute_virtual_machines_extensions.compute_virtual_machines_extensions - The virtual machine extension.\n- compute_virtual_machines_run_commands - Resource-type overrides passed to the run command submodule.\n- compute_virtual_machines_run_commands.compute_virtual_machines_run_commands - The virtual machine run command.\n"
  type = object({
    maintenance_configuration_assignments = optional(string, "Microsoft.Maintenance/configurationAssignments@2023-04-01")
    compute_disks                         = optional(string, "Microsoft.Compute/disks@2024-03-02")
    compute_virtual_machines              = optional(string, "Microsoft.Compute/virtualMachines@2025-04-01")
    authorization_locks                   = optional(string, "Microsoft.Authorization/locks@2020-05-01")
    authorization_role_assignments        = optional(string, "Microsoft.Authorization/roleAssignments@2022-04-01")
    insights_diagnostic_settings          = optional(string, "Microsoft.Insights/diagnosticSettings@2021-05-01-preview")
    network_network_interfaces            = optional(string, "Microsoft.Network/networkInterfaces@2024-10-01")
    network_public_ip_addresses           = optional(string, "Microsoft.Network/publicIPAddresses@2024-10-01")
    devtestlab_schedules                  = optional(string, "Microsoft.DevTestLab/schedules@2018-09-15")
    keyvault_vaults_secrets               = optional(string, "Microsoft.KeyVault/vaults/secrets@7.5")

    recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems = optional(object({
      recoveryservices_vaults_backupfabrics_protectioncontainers_protecteditems = optional(string)
    }), {})

    compute_virtual_machines_extensions = optional(object({
      compute_virtual_machines_extensions = optional(string)
    }), {})

    compute_virtual_machines_run_commands = optional(object({
      compute_virtual_machines_run_commands = optional(string)
    }), {})
  })
  default = {}
}

variable "retry" {
  description = "Retry configuration applied to every AzAPI resource managed by the module and its submodules.\nDefaults to null (no custom retry).\n\n- error_message_regex - (Optional) A list of regex patterns matching error messages that trigger a retry.\n- interval_seconds - (Optional) Initial interval between retries in seconds.\n- max_interval_seconds - (Optional) Maximum interval between retries in seconds.\n\nSee <https://registry.terraform.io/providers/Azure/azapi/latest/docs/resources/resource#retry> for full semantics.\n"
  type = object({
    error_message_regex  = optional(list(string))
    interval_seconds     = optional(number)
    max_interval_seconds = optional(number)
  })
  default = null
}

variable "role_assignments" {
  description = "A map of role definitions and scopes to be assigned as part of this resources implementation.  Two forms are supported. Assignments against this virtual machine resource scope and assignments to external resource scopes using the system managed identity.\n\n- <map key> - Use a custom map key to define each role assignment configuration for this virtual machine\n  - principal_id                               = (optional) - The ID of the Principal (User, Group or Service Principal) to assign the Role Definition to. Changing this forces a new resource to be created.\n  - role_definition_id_or_name                 = (Optional) - The Scoped-ID of the Role Definition or the built-in role name. Changing this forces a new resource to be created. Conflicts with role_definition_name\n  - condition                                  = (Optional) - The condition that limits the resources that the role can be assigned to. Changing this forces a new resource to be created.\n  - condition_version                          = (Optional) - The version of the condition. Possible values are 1.0 or 2.0. Changing this forces a new resource to be created.\n  - description                                = (Optional) - The description for this Role Assignment. Changing this forces a new resource to be created.\n  - skip_service_principal_aad_check           = (Optional) - If the principal_id is a newly provisioned Service Principal set this value to true to skip the Azure Active Directory check which may fail due to replication lag. This argument is only valid if the principal_id is a Service Principal identity. Defaults to false.\n  - delegated_managed_identity_resource_id     = (Optional) - The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created.\n  - principal_type                             = (Optional) - The type of the principal_id. Possible values are User, Group and ServicePrincipal. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.\n\nExample Inputs:\n\nhcl\n#typical assignment example. It is also common for the scope resource ID to be a terraform resource reference like azurerm_resource_group.example.id\nrole_assignments = {\n  role_assignment_1 = {\n    #assign a built-in role to the virtual machine\n    role_definition_id_or_name                 = \"Storage Blob Data Contributor\"\n    principal_id                               = data.azuread_client_config.current.object_id\n    description                                = \"Example for assigning a role to an existing principal for the virtual machine scope\"\n  }\n}\n\n"
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    condition                              = optional(string, null)
    condition_version                      = optional(string, null)
    delegated_managed_identity_resource_id = optional(string, null)
    description                            = optional(string, null)
    principal_type                         = optional(string, null)
    skip_service_principal_aad_check       = optional(bool, false)

    }
  ))
  default = {}
}

variable "role_assignments_system_managed_identity" {
  description = "A map of role definitions and scopes to be assigned as part of this resources implementation.  Two forms are supported. Assignments against this virtual machine resource scope and assignments to external resource scopes using the system managed identity.\n\n- <map key> - Use a custom map key to define each role assignment configuration assigned to the system managed identity of this virtual machine\n  - role_definition_id_or_name                 = (Required) - The Scoped-ID of the Role Definition or the built-in role name. Changing this forces a new resource to be created. Conflicts with role_definition_name\n  - scope_resource_id                          = (Required) - The scope at which the System Managed Identity Role Assignment applies to, such as /subscriptions/0b1f6471-1bf0-4dda-aec3-111122223333, /subscriptions/0b1f6471-1bf0-4dda-aec3-111122223333/resourceGroups/myGroup, or /subscriptions/0b1f6471-1bf0-4dda-aec3-111122223333/resourceGroups/myGroup/providers/Microsoft.Compute/virtualMachines/myVM, or /providers/Microsoft.Management/managementGroups/myMG. Changing this forces a new resource to be created.\n  - condition                                  = (Optional) - The condition that limits the resources that the role can be assigned to. Changing this forces a new resource to be created.\n  - condition_version                          = (Optional) - The version of the condition. Possible values are 1.0 or 2.0. Changing this forces a new resource to be created.\n  - description                                = (Optional) - The description for this Role Assignment. Changing this forces a new resource to be created.\n  - skip_service_principal_aad_check           = (Optional) - If the principal_id is a newly provisioned Service Principal set this value to true to skip the Azure Active Directory check which may fail due to replication lag. This argument is only valid if the principal_id is a Service Principal identity. Defaults to false.\n  - delegated_managed_identity_resource_id     = (Optional) - The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created.\n  - principal_type                             = (Optional) - The type of the principal_id. Possible values are User, Group and ServicePrincipal. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.\nExample Inputs:\n\nhcl\n#typical assignment example. It is also common for the scope resource ID to be a terraform resource reference like azurerm_resource_group.example.id\nrole_assignments_system_managed_identity = {\n  role_assignment_1 = {\n    #assign a built-in role to the system assigned managed identity\n    scope_resource_id                          = \"/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/test_resource_group/providers/Microsoft.Storage/storageAccounts/examplestorageacct\"\n    role_definition_id_or_name                 = \"Storage Blob Data Contributor\"\n    description                                = \"Example for assigning a role to the vm system managed identity\"\n  }\n}\n\n"
  type = map(object({
    role_definition_id_or_name             = string
    scope_resource_id                      = string
    condition                              = optional(string, null)
    condition_version                      = optional(string, null)
    description                            = optional(string, null)
    skip_service_principal_aad_check       = optional(bool, false)
    delegated_managed_identity_resource_id = optional(string, null)
    principal_type                         = optional(string, null)
    }
  ))
  default = {}
}

variable "run_commands" {
  description = "The run_commands variable defines the configuration for Virtual Machine Run Commands. Note that the run command configuration is split into two parts, the run_commands and run_commands_secrets variables. Ensure that the map keys match when using both variables.\nThe following arguments are supported:\n\n - location (Required): The Azure Region where the Virtual Machine Run Command should exist. Changing this forces a new Virtual Machine Run Command to be created.\n - name (Required): Specifies the name of this Virtual Machine Run Command. Changing this forces a new Virtual Machine Run Command to be created.\n - script_source (Required): A source block as defined below. The source of the run command script.\n - error_blob_managed_identity (Optional): An error_blob_managed_identity block as defined below. User-assigned managed Identity that has access to errorBlobUri storage blob.\n - error_blob_uri (Optional): Specifies the Azure storage blob where script error stream will be uploaded.\n - output_blob_managed_identity (Optional): An output_blob_managed_identity block as defined below. User-assigned managed Identity that has access to outputBlobUri storage blob.\n - output_blob_uri (Optional): Specifies the Azure storage blob where script output stream will be uploaded. It can be basic blob URI with SAS token.\n - parameter (Optional): A list of parameter blocks as defined below. The parameters used by the script. If sensitive values are required, use the run_commands_secrets variable and ensure the map keys match.\n - timeouts (Optional): Timeouts for each run command.\n - tags (Optional): A mapping of tags which should be assigned to the Virtual Machine Run Command.\n\n An error_blob_managed_identity block supports the following arguments:\n - client_id (Optional): The client ID of the managed identity.\n - object_id (Optional): The object ID of the managed identity.\n\n An output_blob_managed_identity block supports the following arguments:\n - client_id (Optional): The client ID of the managed identity.\n - object_id (Optional): The object ID of the managed identity.\n\n A parameter block supports the following arguments:\n - map_key (Required): A unique key for the parameter within the run_commands map.\n  - name (Required): The run parameter name. This should be unique for each parameter.\n  - value (Required): The run parameter value.\n\n A script_uri_managed_identity block supports the following arguments:\n - client_id (Optional): The client ID of the managed identity.\n - object_id (Optional): The object ID of the managed identity.\n\n A source block supports the following arguments:\n - command_id (Optional)\n - script (Optional)\n - script_uri (Optional)\n - script_uri_managed_identity (Optional): A script_uri_managed_identity block as defined above.\n\n"
  type = map(object({
    location        = string
    name            = string
    deploy_sequence = optional(number, 3)
    script_source = object({
      command_id = optional(string)
      script     = optional(string)
      script_uri = optional(string)
      script_uri_managed_identity = optional(object({
        client_id = optional(string)
        object_id = optional(string)
      }))
    })
    error_blob_managed_identity = optional(object({
      client_id = optional(string)
      object_id = optional(string)
    }))
    error_blob_uri = optional(string)
    output_blob_managed_identity = optional(object({
      client_id = optional(string)
      object_id = optional(string)
    }))
    output_blob_uri = optional(string)
    parameters = optional(map(object({
      name  = string
      value = string
    })), {})

    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      update = optional(string)
      read   = optional(string)
      })
    )

    tags = optional(map(string))
  }))
  default = {}
}

variable "run_commands_secrets" {
  description = "The run_commands_secrets variable defines the configuration for Virtual Machine Run Command Sensitive values. This requires that the run_commands_secrets map key match the run_commands map key.\nThe following arguments are supported:\n\n - protected_parameters (Optional): A map of protected_parameter blocks as defined below. The protected parameters used by the script.\n  - map_key (Required): A unique key for the parameter within the run_commands map.\n    - name (Required): The run parameter name. This should be unique for each protected parameter.\n    - value (Required): The run parameter value.\n\n  - run_as_password (Optional): Specifies the user account password on the VM when executing the Virtual Machine Run Command.\n  - run_as_user (Optional): Specifies the user account on the VM when executing the Virtual Machine Run Command.\n\n"
  type = map(object({
    protected_parameters = optional(map(object({
      name  = string
      value = string
    })), {})
    run_as_password = optional(string)
    run_as_user     = optional(string)
  }))
  default = {}
}

variable "secrets" {
  description = "A list of objects defining VM secrets with the following attributes:\n\n- key_vault_id = (Required) The ID of the Key Vault from which all Secrets should be sourced.\n- certificate  = A set of object describing the secret certificate using the following attributes:\n  - url   = (Required) The Secret URL of a Key Vault Certificate. This can be sourced from the secret_id field within the azurerm_key_vault_certificate Resource.\n  - store = (Optional) The certificate store on the Virtual Machine where the certificate should be added. Required when use with Windows Virtual Machine.\n\nExample Inputs:\n\nhcl\nsecrets = [\n  {\n    key_vault_id = azurerm_key_vault.example.id\n    certificate = [\n      {\n        url = azurerm_key_vault_certificate.example.secret_id\n        store = \"My\"\n      }\n    ]\n  }\n]\n\n"
  type = list(object({
    key_vault_id = string
    certificate = set(object({
      url   = string
      store = optional(string)
    }))
  }))
  default = []
}

variable "secure_boot_enabled" {
  description = "(Optional) Specifies whether secure boot should be enabled on the virtual machine. The module does not recreate the virtual machine when this changes."
  type        = bool
  default     = null
}

variable "shutdown_schedules" {
  description = "This map of objects describes an auto-shutdown schedule for the virtual machine.  The default is to not have a shutdown schedule.\n\nAzure names the schedule after the virtual machine, so a machine can only have one. Supply at most one entry in this map.\n\n- <map key> - Use a custom map key for the shutdown schedule definition\n  - daily_recurrence_time = (Required) The time each day when the schedule takes effect. Must match the format HHmm where HH is 00-23 and mm is 00-59 (e.g. 0930, 2300, etc.)\n  - enabled = (Required) Designates whether the shutdown schedule is enabled.  Defaults to true when a schedule is configured.\n  - notification_settings = (Required) The notification setting object for this schedule.\n    - enabled = (Required) Whether to enable pre-shutdown notifications.  Possible values are true or false.\n    - email = (Optional) = Email address or multiple email addresses separated by a semi-colon where the notification emails will be sent.\n    - time_in_minutes = (Optional) TIme in minutes between 15 and 120 before a shutdown event at which a notification will be sent.  Defaults to \"30\".\n    - webhook_url = (Optional) The webhook URL to which notifications will be sent. Azure currently accepts this value and then discards it, so it is absent from every read and each plan will report it as a pending change. Leave it unset until the service honours it again.\n  - tags = (Optional) - Tags to apply to the shutdown schedules resource.\n  - timezone = (Required) - The time zone ID (e.g. Pacific Standard time).\n\nExample Input:\nhcl\n  shutdown_schedules = {\n    test_schedule = {\n      daily_recurrence_time = \"1700\"\n      enabled               = true\n      timezone              = \"Pacific Standard Time\"\n      notification_settings = {\n        enabled         = true\n        email           = \"example@example.com;example2@example.com\"\n        time_in_minutes = \"15\"\n      }\n    }\n  }\n\n\n"
  type = map(object({
    daily_recurrence_time = string
    notification_settings = optional(object({
      enabled         = optional(bool, false)
      email           = optional(string, null)
      time_in_minutes = optional(string, "30")
      webhook_url     = optional(string, null)
    }), { enabled = false })
    timezone = string
    enabled  = optional(bool, true)
    tags     = optional(map(string), null)
  }))
  default = {}
}

variable "sku_size" {
  description = "The sku value to use for this virtual machine"
  type        = string
  default     = "Standard_D2ds_v5"
}

variable "source_image_reference" {
  description = "The source image to use when building the virtual machine. Either source_image_resource_id or source_image_reference must be set and both can not be null at the same time. Not used when os_managed_disk_id is set.\n\n- publisher = (Required) Specifies the publisher of the image this virtual machine should be created from.  Changing this forces a new virtual machine to be created.\n- offer     = (Required) Specifies the offer of the image used to create this virtual machine.  Changing this forces a new virtual machine to be created.\n- sku       = (Required) Specifies the sku of the image used to create this virutal machine.  Changing this forces a new virtual machine to be created.\n- version   = (Required) Specifies the version of the image used to create this virutal machine.  Changing this forces a new virtual machine to be created.\n\nExample Inputs:\n\nhcl\n#Linux example:\nsource_image_reference = {\n  publisher = \"Canonical\"\n  offer     = \"0001-com-ubuntu-server-focal\"\n  sku       = \"20_04-lts\"\n  version   = \"latest\"\n}\n\n#Windows example:\nsource_image_reference = {\n  publisher = \"MicrosoftWindowsServer\"\n  offer     = \"WindowsServer\"\n  sku       = \"2019-Datacenter\"\n  version   = \"latest\"\n}\n\n"
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = { "offer" : "WindowsServer", "publisher" : "MicrosoftWindowsServer", "sku" : "2022-datacenter-g2", "version" : "latest" }
}

variable "source_image_resource_id" {
  description = "The Azure resource ID of the source image used to create the VM. Either source_image_resource_id or source_image_reference must be set and both can not be null at the same time. Not used when os_managed_disk_id is set.\n\n> Note: This must be a generalized image. Specialized images are not supported here, because the azurerm provider always sends an OSProfile alongside a source image and Azure rejects that with InvalidParameter: Parameter OSProfile is not allowed with a specialized image. See [hashicorp/terraform-provider-azurerm#7772](https://github.com/hashicorp/terraform-provider-azurerm/issues/7772).\n>\n> To deploy from a specialized image, create a managed disk from the image version with azurerm_managed_disk (create_option = \"FromImage\" and gallery_image_reference_id), then attach it using os_managed_disk_id and os_disk_attach_mode = true. A working example can be found in the [./examples/linux_specialized_gallery_image](https://github.com/Azure/terraform-azurerm-avm-res-compute-virtualmachine/tree/main/examples/linux_specialized_gallery_image) directory within the GitHub Repository.\n"
  type        = string
  default     = null
}

variable "tags" {
  description = "Map of tags to be assigned to this resource"
  type        = map(string)
  default     = null
}

variable "termination_notification" {
  description = "optional Termination notification object with the following attributes:\n\n- enabled = (Optional) - Should the termination notification be enabled on this Virtual Machine? Defaults to false\n- timeout = (Optional) - Length of time (in minutes, between 5 and 15) a notification to be sent to the VM on the instance metadata server till the VM gets deleted. The time duration should be specified in ISO 8601 format. Defaults to PT5M.\n\nExample Inputs:\n\nhcl\ntermination_notification = {\n  enabled = true\n  timeout = \"PT5M\"\n}\n\n"
  type = object({
    enabled = optional(bool, false)
    timeout = optional(string, "PT5M")
  })
  default = null
}

variable "timeouts" {
  description = "Default per-operation timeouts applied to every AzAPI resource managed by the module and its\nsubmodules, and used as the fallback for the extension and run command resources. Defaults to\nnull (provider defaults). Each value is a Go duration string, for example 30m or 1h.\n\nExtensions and run commands resolve their timeouts in this order: the per-item timeouts on the\nindividual extensions or run_commands entry, then the deprecated\ntimeouts_by_resource_type input, then this variable.\n\n- create - (Optional) Timeout for create operations.\n- read - (Optional) Timeout for read operations.\n- update - (Optional) Timeout for update operations.\n- delete - (Optional) Timeout for delete operations.\n"
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}

variable "timeouts_by_resource_type" {
  description = "DEPRECATED: This input carries the per-resource-type timeouts that timeouts used to hold. The\ntimeouts input now takes the flat AVM shape required by TFFR7, which applies to every AzAPI\nresource in the module, so the per-resource-type form moved here. This input will be removed with\nthe release of version v1.0.0; prefer the per-item timeouts on an individual extensions or\nrun_commands entry, or the module-wide timeouts input.\n\nValues here take precedence over timeouts and are overridden by a per-item timeouts.\n\n- azurerm_virtual_machine_extension - Timeouts applied to virtual machine extensions.\n- azurerm_virtual_machine_run_command - Timeouts applied to virtual machine run commands.\n"
  type = object({
    azurerm_virtual_machine_extension = optional(object({
      create = optional(string)
      delete = optional(string)
      update = optional(string)
      read   = optional(string)
    }), {})
    azurerm_virtual_machine_run_command = optional(object({
      create = optional(string)
      delete = optional(string)
      update = optional(string)
      read   = optional(string)
    }), {})
  })
  default = {}
}

variable "timezone" {
  description = "(Optional) Specifies the Time Zone which should be used by the Windows Virtual Machine, [the possible values are defined here](https://jackstromberg.com/2017/01/list-of-time-zones-consumed-by-azure/). Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "user_data" {
  description = "(Optional) The Base64-Encoded User Data which should be used for this Virtual Machine."
  type        = string
  default     = null
}

variable "virtual_machine_scale_set_resource_id" {
  description = "(Optional) Specifies the Orchestrated Virtual Machine Scale Set that this Virtual Machine should be created within. Conflicts with availability_set_id. Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "vm_additional_capabilities" {
  description = "Object describing virtual machine additional capabilities using the following attributes:\n\n- ultra_ssd_enabled = (Optional) Should the capacity to enable Data Disks of the UltraSSD_LRS storage account type be supported on this Virtual Machine? Defaults to false.\n- hibernation_enabled = (Optional) Whether to enable the hiberation capability or not.\n- enable_fips1403_encryption = (Optional) Whether to enable FIPS 140-3 encryption for Linux VM extension protected settings. Defaults to null, which omits the setting. This does not configure FIPS mode inside the guest OS. The guest OS, Azure Linux Guest Agent, and extensions must meet the [FIPS 140-3 prerequisites](https://learn.microsoft.com/en-us/azure/virtual-machines/extensions/agent-linux-fips).\n\nThe default VM API version, Microsoft.Compute/virtualMachines@2025-04-01, supports enable_fips1403_encryption without a resource_types override. Schema validation stays enabled.\n\nExample Inputs:\n\nhcl\nvm_additional_capabilities = {\n  ultra_ssd_enabled          = true\n  enable_fips1403_encryption = true\n}\n\n"
  type = object({
    ultra_ssd_enabled          = optional(bool, false)
    hibernation_enabled        = optional(bool, null)
    enable_fips1403_encryption = optional(bool, null)
  })
  default = null
}

variable "vtpm_enabled" {
  description = "(Optional) Specifies whether vTPM should be enabled on the virtual machine. The module does not recreate the virtual machine when this changes."
  type        = bool
  default     = null
}

variable "winrm_listeners" {
  description = "Set of objects describing the winRM listener configuration for windows VM's using the following attributes:\n\n- protocol        = (Required) Specifies Specifies the protocol of listener. Possible values are Http or Https\n- certificate_url = (Optional) The Secret URL of a Key Vault Certificate, which must be specified when protocol is set to Https. Changing this forces a new resource to be created.\n\nExample Inputs:\n\nhcl\n#https example\nwinrm_listeners = [\n  {\n  protocol = \"Https\"\n  certificate_url = data.azurerm_keyvault_secret.example.secret_id\n  }\n]\n#http example\nwinrm_listeners = [\n  {\n    protocol = \"Http\"\n  }\n]\n\n"
  type = set(object({
    protocol        = string
    certificate_url = optional(string)
  }))
  default = []
}

variable "zone" {
  description = "The Availability Zone which the Virtual Machine should be allocated in, only one zone would be accepted. If set then this module won't create azurerm_availability_set resource. Changing this forces a new resource to be created. This has been moved to a required value to comply with WAF guidance to intentionally select zones for resources as part of resource architectures. If deploying to a region without zones, set this value to null."
  type        = string
  default     = ""
}
