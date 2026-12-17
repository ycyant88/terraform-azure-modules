variable "authorization_key" {
  description = "The authorization key for the connection. This field is required only if the type is an ExpressRoute connection"
  type        = string
  default     = null
}

variable "connection_mode" {
  description = "Possible values are Default, InitiatorOnly and ResponderOnly. Defaults to Default"
  type        = string
  default     = "Default"
}

variable "connection_protocol" {
  description = "Possible values are IKEv1 and IKEv2. Defaults to IKEv2. Changing this forces a new resource to be created. -> Note: Only valid for IPSec connections on virtual network gateways with SKU VpnGw1, VpnGw2, VpnGw3, VpnGw1AZ, VpnGw2AZ or VpnGw3AZ."
  type        = string
  default     = "IKEv2"
}

variable "custom_bgp_addresses" {
  description = "Custom APIPA Adresses for BGP\n\n- primary - (Required) - A single IP address that is part of the azurerm_virtual_network_gateway ip_configuration (first one)\n- secondary - (Optional) - A single IP address that is part of the azurerm_virtual_network_gateway ip_configuration (second one). Configure in an Active/Active Gateway setting.\n"
  type = object({
    primary   = string
    secondary = optional(string, null)
  })
  default = null
}

variable "dpd_timeout_seconds" {
  description = "The dead peer detection timeout of this connection in seconds. Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "egress_nat_rule_resource_ids" {
  description = "A list of the egress NAT Rule Ids."
  type        = list(string)
  default     = null
}

variable "enable_bgp" {
  description = "If true, BGP (Border Gateway Protocol) is enabled for this connection. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_telemetry" {
  description = "This variable controls whether or not telemetry is enabled for the module.\nFor more information see <https://aka.ms/avm/telemetryinfo>.\nIf it is set to false, then no telemetry will be collected.\n"
  type        = bool
  default     = true
}

variable "express_route_circuit_resource_id" {
  description = "The ID of the Express Route Circuit when creating an ExpressRoute connection (i.e. when type is ExpressRoute). The Express Route Circuit can be in the same or in a different subscription. Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "express_route_gateway_bypass" {
  description = "If true, data packets will bypass ExpressRoute Gateway for data forwarding This is only valid for ExpressRoute connections"
  type        = bool
  default     = null
}

variable "ingress_nat_rule_resource_ids" {
  description = "A list of the ingress NAT Rule Ids."
  type        = list(string)
  default     = null
}

variable "ipsec_policy" {
  description = "CIDR blocks for traffic selectors\n\n-  dh_group               - (Required) - The DH group used in IKE phase 1 for initial SA. Valid options are DHGroup1, DHGroup14, DHGroup2, DHGroup2048, DHGroup24, ECP256, ECP384, or None.\n-  ike_encryption         - (Required) - The IKE encryption algorithm. Valid options are AES128, AES192, AES256, DES, DES3, GCMAES128, or GCMAES256.\n-  ike_integrity          - (Required) - The IKE integrity algorithm. Valid options are GCMAES128, GCMAES256, MD5, SHA1, SHA256, or SHA384.\n-  ipsec_encryption       - (Required) - The IPSec encryption algorithm. Valid options are AES128, AES192, AES256, DES, DES3, GCMAES128, GCMAES192, GCMAES256, or None.\n-  ipsec_integrity        - (Required) - The IPSec integrity algorithm. Valid options are GCMAES128, GCMAES192, GCMAES256, MD5, SHA1, or SHA256.\n-  pfs_group              - (Required) - The DH group used in IKE phase 2 for new child SA. Valid options are ECP256, ECP384, PFS1, PFS14, PFS2, PFS2048, PFS24, PFSMM, or None.\n-  sa_datasize            - (Optional) - The IPSec SA payload size in KB. Must be at least 1024 KB. Defaults to 102400000 KB.\n-  sa_lifetime            - (Optional) - The IPSec SA lifetime in seconds. Must be at least 300 seconds. Defaults to 27000 seconds.\n\n"
  type = map(object({
    dh_group         = string
    ike_encryption   = string
    ike_integrity    = string
    ipsec_encryption = string
    ipsec_integrity  = string
    pfs_group        = string
    sa_datasize      = optional(string)
    sa_lifetime      = optional(string)

  }))
  default = {}
}

variable "local_azure_ip_address_enabled" {
  description = "Use private local Azure IP for the connection. Changing this forces a new resource to be created."
  type        = bool
  default     = null
}

variable "local_network_gateway_resource_id" {
  description = "The ID of the Azure Local Network Gateway to connect to when creating a Site-to-Site connection."
  type        = string
  default     = null
}

variable "location" {
  description = "Azure region where the resource should be deployed."
  type        = string
  default     = ""
}

variable "lock" {
  description = "Controls the Resource Lock configuration for this resource. The following properties can be specified:\n\n- kind - (Required) The type of lock. Possible values are \\\"CanNotDelete\\\" and \\\"ReadOnly\\\".\n- name - (Optional) The name of the lock. If not specified, a name will be generated based on the kind value. Changing this forces the creation of a new resource.\n"
  type = object({
    kind = string
    name = optional(string, null)
  })
  default = null
}

variable "name" {
  description = "Connection name"
  type        = string
  default     = ""
}

variable "private_link_fast_path_enabled" {
  description = "Bypass the Express Route gateway when accessing private-links. When enabled express_route_gateway_bypass must be set to true.  Defaults to false."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "The resource group where the resources will be deployed."
  type        = string
  default     = ""
}

variable "routing_weight" {
  description = "The routing weight. Defaults to 10"
  type        = number
  default     = null
}

variable "shared_key" {
  description = "value of the shared key for both ends of the connection."
  type        = string
  default     = null
}

variable "tags" {
  description = "(Optional) Tags of the resource."
  type        = map(string)
  default     = null
}

variable "traffic_selector_policy" {
  description = "CIDR blocks for traffic selectors\n\n- local_address_cidrs - Required - List of local address CIDRs.\n- remote_address_cidrs - Required - List of Remote Address CIDRs.\n"
  type = map(object({
    local_address_cidrs  = list(string)
    remote_address_cidrs = list(string)
  }))
  default = {}
}

variable "type" {
  description = "The type of connection. Must be one of 'Vnet2Vnet', 'ExpressRoute', or 'IPsec'."
  type        = string
  default     = ""
}

variable "use_policy_based_traffic_selectors" {
  description = "If true, policy-based traffic selectors are enabled for this connection. Enabling policy-based traffic selectors requires an ipsec_policy block."
  type        = bool
  default     = null
}

variable "virtual_network_gateway_resource_id" {
  description = "The ID of the Azure Virtual Network Gateway to connect to."
  type        = string
  default     = ""
}
