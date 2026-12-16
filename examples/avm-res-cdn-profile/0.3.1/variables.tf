variable "cdn_endpoint_custom_domains" {
  description = "  Manages a map of CDN Endpoint Custom Domains. A CDN Endpoint Custom Domain is a custom domain that is associated with a CDN Endpoint.\n\n - cdn_endpoint_key - (Required) key of the endpoint defined in variable cdn_endpoints.\n - dns_zone - (Required) A map of DNS Zone details for the custom domain. Each dns_zone block supports the following: -\n  - is_azure_dns_zone - (Required) Is the custom domain hosted on Azure DNS Zone?\n  - name - (Required) The name of the DNS Zone for the custom domain.\n  - cname_record_name - (Required) The name of the CNAME record to create in the DNS Zone.\n  - ttl - (Required) The TTL of the CNAME record.\n  - tags - (Optional) A mapping of tags to assign to the CNAME record.\n  - azure_dns_zone_resource_group_name_name - (Optional) The name of the Azure resource group where the DNS Zone is located. This is required if the DNS Zone is in azure.\n - name - (Required) The name which should be used for this CDN Endpoint Custom Domain. Changing this forces a new CDN Endpoint Custom Domain to be created.\n - cdn_managed_https block supports the following:\n  - certificate_type - (Required) The type of HTTPS certificate. Possible values are Shared and Dedicated.\n  - protocol_type - (Required) The type of protocol. Possible values are ServerNameIndication and IPBased.\n  - tls_version - (Optional) The minimum TLS protocol version that is used for HTTPS. Possible values are TLS10 (representing TLS 1.0/1.1), TLS12 (representing TLS 1.2) and None (representing no minimums). Defaults to TLS12.\n - user_managed_https block supports the following:\n  - key_vault_certificate_id - (Optional) The ID of the Key Vault Certificate that contains the HTTPS certificate. This is deprecated in favor of key_vault_secret_id.\n  - key_vault_secret_id - (Optional) The ID of the Key Vault Secret that contains the HTTPS certificate.\n  - tls_version - (Optional) The minimum TLS protocol version that is used for HTTPS. Possible values are TLS10 (representing TLS 1.0/1.1), TLS12 (representing TLS 1.2) and None (representing no minimums). Defaults to TLS12.\n Example Input:\n\n  terraform\n  cdn_endpoint_custom_domains = {\n    cdn1 = {\n      cdn_endpoint_key = \"ep1\"\n      dns_zone = {\n        is_azure_dns_zone                  = true\n        name                               = data.azurerm_dns_zone.dns.name\n        cname_record_name                  = \"www\"\n        azure_dns_zone_resource_group_name = data.azurerm_dns_zone.dns.resource_group_name\n      }\n      name = \"example-domain\"\n      cdn_managed_https = {\n        certificate_type = \"Dedicated\"\n        protocol_type    = \"ServerNameIndication\"\n        tls_version      = \"TLS12\"\n      }\n    }\n  }\n  \n  Note: You may face issue in destroying the CDN custom domain when running \"terraform destroy\" because it requires the Cname record in the DNS zone to be deleted first. In such case run the below commands (only once per subscription) before running the \"terraform destroy\" command :-\n\n  cli\n  \\\\run below command to register feature to bypass cname check for custom domain deletion\n  az feature register --namespace Microsoft.Cdn --name BypassCnameCheckForCustomDomainDeletion\n\n  \\\\run below command to check status of the registeration of the feature\n  az feature list -o table --query \"[?contains(name, 'Microsoft.Cdn/BypassCnameCheckForCustomDomainDeletion')].{Name:name,State:properties.state}\"\n\n  \\\\run below command once registeration is completed\n  az provider register --namespace Microsoft.Cdn\n  \n\n"
  type = map(object({
    cdn_endpoint_key = string
    dns_zone = optional(object({
      is_azure_dns_zone                  = bool
      name                               = string
      cname_record_name                  = string
      ttl                                = number
      tags                               = optional(map(string))
      azure_dns_zone_resource_group_name = optional(string, null)
    }))
    name = string
    cdn_managed_https = optional(object({
      certificate_type = string
      protocol_type    = string
      tls_version      = optional(string, "TLS12")
    }))
    user_managed_https = optional(object({
      key_vault_certificate_id = optional(string)
      key_vault_secret_id      = optional(string)
      tls_version              = optional(string)
    }))
  }))
  default = {}
}

variable "cdn_endpoint_location" {
  description = "The Azure location to use for legacy CDN endpoints. When omitted, this defaults to location for backward compatibility."
  type        = string
  default     = null
}

variable "cdn_endpoints" {
  description = "  Manages a map of CDN Endpoints. A CDN Endpoint is the entity within a CDN Profile containing configuration information regarding caching behaviours and origins.\n\n  - name - (Required) The name of the CDN Endpoint. Changing this forces a new CDN Endpoint to be created.\n  - tags - (Optional) A mapping of tags to assign to the CDN Endpoint.\n  - is_http_allowed - (Optional) Is HTTP allowed for the CDN Endpoint? Defaults to false.\n  - is_https_allowed - (Optional) Is HTTPS allowed for the CDN Endpoint? Defaults to true.\n  - content_types_to_compress - (Optional) A list of content types to compress.The value for the elements should be MIME types.Defaults to [].\n  - geo_filters - (Optional) A map of geo filters to apply to the CDN Endpoint. Each geo_filter block supports fields documented below: -\n    - relative_path - (Required) The relative path for the geo filter. Must be \"/\" for Standard_Microsoft. Must be unique across all filters. Only one allowed for Standard_Microsoft.\n    - action - (Required) The action to take when the filter is matched. Allowed values are Allow or Block.\n    - country_codes - (Required) A list of two-letter country codes to match. E.g. [\"US\", \"CA\"].\n  - is_compression_enabled - (Optional) Is compression enabled for the CDN Endpoint? Defaults to false.\n  - querystring_caching_behaviour - (Optional) The query string caching behaviour for the CDN Endpoint. Allowed values are IgnoreQueryString, BypassCaching, UseQueryString. NotSet value can be used for premium verizon. Defaults to IgnoreQueryString.\n  - optimization_type - (Optional) The optimization type for the CDN Endpoint. Allowed values are DynamicSiteAcceleration, GeneralMediaStreaming, GeneralWebDelivery, LargeFileDownload, VideoOnDemandMediaStreaming.\n  - origins - (Required) A map of origins to associate with the CDN Endpoint. Each origins block supports fields documented below: -\n    - name - (Required) The name of the origin.\n    - host_name - (Required) The host name of the origin.\n    - http_port - (Optional) The HTTP port of the origin. Defaults to 80.\n    - https_port - (Optional) The HTTPS port of the origin. Defaults to 443.\n  - origin_host_header - (Optional) The host header to send to the origin. Changing this forces a new CDN Endpoint to be created.\n  - origin_path - (Optional) The path to the origin. Must start with / e.g. \"/media\".\n  - probe_path - (Optional) The path to the probe. Must start with / e.g. \"/foo.bar\".\n  - global_delivery_rule - (Optional) A global delivery rule block as defined below: -\n    - cache_expiration_action - (Optional) A list of cache expiration action blocks as defined below: -\n      - behavior - (Required) The behavior of the cache expiration action. Allowed values are BypassCache, Override, SetIfMissing.\n      - duration - (Optional) The duration of the cache expiration action. Only allowed when behavior is Override or SetIfMissing. Format: [d.]hh:mm:ss e.g. \"1.10:30:00\".\n    - cache_key_query_string_action - (Optional) A list of cache key query string action blocks as defined below: -\n      - behavior - (Required) The behavior of the cache key query string action. Allowed values are Exclude, ExcludeAll, Include, IncludeAll.\n      - parameters - (Optional) The parameters of the cache key query string action. E.g. \"*\".\n    - modify_request_header_action - (Optional) A list of modify request header action blocks as defined below: -\n      - action - (Required) The action of the modify request header action. Allowed values are Append, Delete, Overwrite.\n      - name - (Required) The name of the modify request header action.\n      - value - (Optional) The value of the modify request header action. Only needed if action is Append or Overwrite.\n    - modify_response_header_action - (Optional) A list of modify response header action blocks as defined below: -\n      - action - (Required) The action of the modify response header action. Allowed values are Append, Delete, Overwrite.\n      - name - (Required) The name of the modify response header action.\n      - value - (Optional) The value of the modify response header action. Only needed if action is Append or Overwrite.\n    - url_redirect_action - (Optional) A list of URL redirect action blocks as defined below: -\n      - redirect_type - (Required) The redirect type of the URL redirect action. Allowed values are Found, Moved, PermanentRedirect, TemporaryRedirect.\n      - protocol - (Optional) The protocol of the URL redirect action. Allowed values are MatchRequest, Http, Https. Defaults to Https.\n      - hostname - (Optional) The hostname of the URL redirect action.\n      - path - (Optional) The path of the URL redirect action. Should begin with /.\n      - fragment - (Optional) The fragment of the URL redirect action. Specifies the fragment part of the URL. This value must not start with a #.\n      - query_string - (Optional) The query string of the URL redirect action. Specifies the query string part of the URL. This value must not start with a ? or & and must be in <key>=<value> format separated by &.\n    - url_rewrite_action - (Optional) A list of URL rewrite action blocks as defined below: -\n      - source_pattern - (Required) The source pattern of the URL rewrite action. This value must start with a / and can't be longer than 260 characters.\n      - destination - (Required) The destination of the URL rewrite action. This value must start with a / and can't be longer than 260 characters.\n      - preserve_unmatched_path - (Optional) Specifies whether to preserve the unmatched path. Defaults to true.\n  - delivery_rules - (Optional) A list of delivery rules blocks as defined below: -\n    - name - (Required) The name of the delivery rule.\n    - order - (Required) The order of the delivery rule.\n    - cache_expiration_action - (Optional) A cache expiration action block as defined below: -\n      - behavior - (Required) The behavior of the cache expiration action.\n      - duration - (Optional) The duration of the cache expiration action.\n    - cache_key_query_string_action - (Optional) A cache key query string action block as defined below: -\n      - behavior - (Required) The behavior of the cache key query string action.\n      - parameters - (Optional) The parameters of the cache key query string action.\n    - cookies_condition - (Optional) A cookies condition block as defined below: -\n      - selector - (Required) The selector of the cookies condition.\n      - operator - (Required) The operator of the cookies condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the cookies condition.\n      - transforms - (Optional) The transforms of the cookies condition.\n    - device_condition - (Optional) A device condition block as defined below: -\n      - operator - (Optional) The operator of the device condition. Defaults to Equal.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Required) The match values of the device condition.\n    - http_version_condition - (Optional) An HTTP version condition block as defined below: -\n      - operator - (Optional) The operator of the HTTP version condition. Defaults to Equal.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Required) The match values of the HTTP version condition.\n    - modify_request_header_action - (Optional) A modify request header action block as defined below: -\n      - action - (Required) The action of the modify request header action.\n      - name - (Required) The name of the modify request header action.\n      - value - (Optional) The value of the modify request\n    - modify_response_header_action - (Optional) A modify response header action block as defined below: -\n      - action - (Required) The action of the modify response header action.\n      - name - (Required) The name of the modify response header action.\n      - value - (Optional) The value of the modify response header action.\n    - post_arg_condition - (Optional) A post argument condition block as defined below: -\n      - selector - (Required) The selector of the post argument condition.\n      - operator - (Required) The operator of the post argument condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the post argument condition.\n      - transforms - (Optional) The transforms of the post argument condition.\n    - query_string_condition - (Optional) A query string condition block as defined below: -\n      - operator - (Required) The operator of the query string condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the query string condition.\n      - transforms - (Optional) The transforms of the query string condition.\n    - remote_address_condition - (Optional) A remote address condition block as defined below: -\n      - operator - (Required) The operator of the remote address condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the remote address condition.\n    - request_body_condition - (Optional) A request body condition block as defined below: -\n      - operator - (Required) The operator of the request body condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the request body condition.\n      - transforms - (Optional) The transforms of the request body condition.\n    - request_header_condition - (Optional) A request header condition block as defined below: -\n      - selector - (Required) The selector of the request header condition.\n      - operator - (Required) The operator of the request header condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the request header condition.\n      - transforms - (Optional) The transforms of the request header condition.\n    - request_method_condition - (Optional) A request method condition block as defined below: -\n      - operator - (Optional) The operator of the request method condition. Defaults to Equal.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Required) The match values of the request method condition.\n    - request_scheme_condition - (Optional) A request scheme condition block as defined below: -\n      - operator - (Optional) The operator of the request scheme condition. Defaults to Equal.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Required) The match values of the request scheme condition.\n    - request_uri_condition - (Optional) A request URI condition block as defined below: -\n      - operator - (Required) The operator of the request URI condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the request URI condition.\n      - transforms - (Optional) The transforms of the request URI condition.\n    - url_file_extension_condition - (Optional) A URL file extension condition block as defined below: -\n      - operator - (Required) The operator of the URL file extension condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the URL file extension condition.\n      - transforms - (Optional) The transforms of the URL file extension condition.\n    - url_file_name_condition - (Optional) A URL file name condition block as defined below: -\n      - operator - (Required) The operator of the URL file name condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the URL file name condition.\n      - transforms - (Optional) The transforms of the URL file name condition.\n    - url_path_condition - (Optional) A URL path condition block as defined below: -\n      - operator - (Required) The operator of the URL path condition.\n      - negate_condition - (Optional) Should the condition be negated? Defaults to false.\n      - match_values - (Optional) The match values of the URL path condition.\n      - transforms - (Optional) The transforms of the URL path condition.\n    - url_redirect_action - (Optional) A URL redirect action block as defined below: -\n      - redirect_type - (Required) The redirect type of the URL redirect action.\n      - protocol - (Optional) The protocol of the URL redirect action. Defaults to MatchRequest.\n      - hostname - (Optional) The hostname of the URL redirect action.\n      - path - (Optional) The path of the URL redirect action. Should begin with /.\n      - fragment - (Optional) The fragment of the URL redirect action. Specifies the fragment part of the URL. This value must not start with a #.\n      - query_string - (Optional) The query string of the URL redirect action. Specifies the query string part of the URL. This value must not start with a ? or & and must be in <key>=<value> format separated by &.\n    - url_rewrite_action - (Optional) A URL rewrite action block as defined below: -\n      - source_pattern - (Required) The source pattern of the URL rewrite action. This value must start with a / and can't be longer than 260 characters.\n      - destination - (Required) The destination of the URL rewrite action. This value must start with a / and can't be longer than 260 characters.\n      - preserve_unmatched_path - (Optional) Specifies whether to preserve the unmatched path. Defaults to true.\n  - diagnostic_setting - (Optional) A diagnostic setting block as defined below: -\n    - name - (Optional) The name of the diagnostic setting. One will be generated if not set, however this will not be unique if you want to create multiple diagnostic setting resources.\n    - log_categories - (Optional) A set of log categories to send to the log analytics workspace. Defaults to [].\n    - log_groups - (Optional) A set of log groups to send to the log analytics workspace. Defaults to [\"allLogs\"].\n    - metric_categories - (Optional) A set of metric categories to send to the log analytics workspace. Defaults to [\"AllMetrics\"].\n    - log_analytics_destination_type - (Optional) The destination type for the diagnostic setting. Possible values are Dedicated and AzureDiagnostics. Defaults to Dedicated.\n    - workspace_resource_id - (Optional) The resource ID of the log analytics workspace to send logs and metrics to.\n    - storage_account_resource_id - (Optional) The resource ID of the storage account to send logs and metrics to.\n    - event_hub_authorization_rule_resource_id - (Optional) The resource ID of the event hub authorization rule to send logs and metrics to.\n    - event_hub_name - (Optional) The name of the event hub. If none is specified, the default event hub will be selected.\n    - marketplace_partner_resource_id - (Optional) The full ARM resource ID of the Marketplace resource to which you would like to send Diagnostic LogsLogs.\n\n  Example Input:\n\n  terraform\n    cdn_endpoints = {\n      ep1 = {\n        name                          = \"endpoint-ex\"\n        is_http_allowed               = true\n        is_https_allowed              = true\n        querystring_caching_behaviour = \"BypassCaching\"\n        is_compression_enabled        = true\n        optimization_type             = \"GeneralWebDelivery\"\n        geo_filters = { # Only one geo filter allowed for Standard_Microsoft sku\n          gf1 = {\n            relative_path = \"/\"\n            action        = \"Block\"\n            country_codes = [\"AF\", \"GB\"]\n          }\n        }\n        content_types_to_compress = [\n          \"application/eot\",\n          \"application/font\",\n          \"application/font-sfnt\",\n          \"application/javascript\",\n          \"application/json\",\n          \"application/opentype\",\n          \"application/otf\",\n          \"application/pkcs7-mime\",\n          \"application/truetype\",\n          \"application/ttf\",\n          \"application/vnd.ms-fontobject\",\n          \"application/xhtml+xml\",\n          \"application/xml\",\n          \"application/xml+rss\",\n          \"application/x-font-opentype\",\n          \"application/x-font-truetype\",\n          \"application/x-font-ttf\",\n          \"application/x-httpd-cgi\",\n          \"application/x-javascript\",\n          \"application/x-mpegurl\",\n          \"application/x-opentype\",\n          \"application/x-otf\",\n          \"application/x-perl\",\n          \"application/x-ttf\",\n          \"font/eot\",\n          \"font/ttf\",\n          \"font/otf\",\n          \"font/opentype\",\n          \"image/svg+xml\",\n          \"text/css\",\n          \"text/csv\",\n          \"text/html\",\n          \"text/javascript\",\n          \"text/js\",\n          \"text/plain\",\n          \"text/richtext\",\n          \"text/tab-separated-values\",\n          \"text/xml\",\n          \"text/x-script\",\n          \"text/x-component\",\n          \"text/x-java-source\",\n        ]\n        origin_host_header = replace(replace(azurerm_storage_account.storage.primary_blob_endpoint, \"https://\", \"\"), \"/\", \"\")\n        origin_path        = \"/media\"\n        probe_path         = \"/foo.bar\"\n        origins = {\n          og1 = { name = \"origin1\"\n            host_name = replace(replace(azurerm_storage_account.storage.primary_blob_endpoint, \"https://\", \"\"), \"/\", \"\")\n          }\n        }\n        diagnostic_setting = {\n          name                        = \"storage_diag\"\n          log_groups                  = [\"allLogs\"]\n          storage_account_resource_id = azurerm_storage_account.storage.id\n          marketplace_partner_resource_id          = \"/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{partnerResourceProvider}/{partnerResourceType}/{partnerResourceName}\"\n        }\n      }\n    }\n  \n"
  type = map(object({
    name                      = string
    tags                      = optional(map(any))
    is_http_allowed           = optional(bool, false)
    is_https_allowed          = optional(bool, true)
    content_types_to_compress = optional(list(string), [])

    geo_filters = optional(map(object({
      relative_path = string       # must be "/" for Standard_Microsoft. Must be unique across all filters. Only one allowed for Standard_Microsoft
      action        = string       # allowed values: Allow or Block
      country_codes = list(string) # Two letter country codes allows e.g. ["US", "CA"]
    })), {})

    is_compression_enabled        = optional(bool)
    querystring_caching_behaviour = optional(string, "IgnoreQueryString") # allowed values: IgnoreQueryString,BypassCaching ,UseQueryString,NotSet for premium verizon.
    optimization_type             = optional(string)                      # allowed values: DynamicSiteAcceleration,GeneralMediaStreaming,GeneralWebDelivery,LargeFileDownload ,VideoOnDemandMediaStreaming

    origins = map(object({
      name       = string
      host_name  = string
      http_port  = optional(number, 80)
      https_port = optional(number, 443)
    }))

    origin_host_header = optional(string)
    origin_path        = optional(string) # must start with '/' e.g. "/media"
    probe_path         = optional(string) # must start with '/' e.g. "/foo.bar"

    global_delivery_rule = optional(object({
      cache_expiration_action = optional(list(object({
        behavior = string           # Allowed Values: BypassCache, Override and SetIfMissing
        duration = optional(string) # Only allowed when behavior is Override or SetIfMissing. Format: [d.]hh:mm:ss e.g "1.10:30:00"
      })), [])
      cache_key_query_string_action = optional(list(object({
        behavior   = string           # Allowed Values: Exclude, ExcludeAll, Include and IncludeAll
        parameters = optional(string) # Documentation says it is a list but string e.g "*"
      })), [])
      modify_request_header_action = optional(list(object({
        action = string # Allowed Values: Append, Delete and Overwrite
        name   = string
        value  = optional(string) # Only needed if action = Append or Overwrite
      })), [])
      modify_response_header_action = optional(list(object({
        action = string # Allowed Values: Append, Delete and Overwrite
        name   = string
        value  = optional(string) # Only needed if action = Append or Overwrite
      })), [])
      url_redirect_action = optional(list(object({
        redirect_type = string                    # Allowed Values: Found, Moved, PermanentRedirect and TemporaryRedirect
        protocol      = optional(string, "Https") # Allowed Values: MatchRequest, Http and Https
        hostname      = optional(string)
        path          = optional(string) # Should begin with '/'
        fragment      = optional(string) # Specifies the fragment part of the URL. This value must not start with a '#'
        query_string  = optional(string) # Specifies the query string part of the URL. This value must not start with a '?' or '&' and must be in <key>=<value> format separated by '&'.
      })), [])
      url_rewrite_action = optional(list(object({
        source_pattern          = string # (Required) This value must start with a '/' and can't be longer than 260 characters.
        destination             = string # This value must start with a '/' and can't be longer than 260 characters.
        preserve_unmatched_path = optional(bool, true)
      })), [])
    }), {})

    delivery_rules = optional(list(object({
      name  = string
      order = number
      cache_expiration_action = optional(object({
        behavior = string
        duration = optional(string)
      }))
      cache_key_query_string_action = optional(object({
        behavior   = string
        parameters = optional(string)
      }))
      cookies_condition = optional(object({
        selector         = string
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      device_condition = optional(object({
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
        match_values     = list(string)
      }))
      http_version_condition = optional(object({
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
        match_values     = list(string)
      }))
      modify_request_header_action = optional(object({
        action = string
        name   = string
        value  = optional(string)
      }))
      modify_response_header_action = optional(object({
        action = string
        name   = string
        value  = optional(string)
      }))
      post_arg_condition = optional(object({
        selector         = string
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      query_string_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      remote_address_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
      }))

      request_body_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      request_header_condition = optional(object({
        selector         = string
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      request_method_condition = optional(object({
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
        match_values     = list(string)
      }))
      request_scheme_condition = optional(object({
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
        match_values     = list(string)
      }))
      request_uri_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      url_file_extension_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      url_file_name_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      url_path_condition = optional(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      }))
      url_redirect_action = optional(object({
        redirect_type = string
        protocol      = optional(string, "MatchRequest")
        hostname      = optional(string)
        path          = optional(string)
        fragment      = optional(string)
        query_string  = optional(string)
      }))
      url_rewrite_action = optional(object({
        source_pattern          = string
        destination             = string
        preserve_unmatched_path = optional(bool, true)
      }))
    })))
    diagnostic_setting = optional(object({
      name                                     = optional(string, null)
      log_categories                           = optional(set(string), [])
      log_groups                               = optional(set(string), [])
      metric_categories                        = optional(set(string), [])
      log_analytics_destination_type           = optional(string, "Dedicated")
      workspace_resource_id                    = optional(string, null)
      storage_account_resource_id              = optional(string, null)
      event_hub_authorization_rule_resource_id = optional(string, null)
      event_hub_name                           = optional(string, null)
      marketplace_partner_resource_id          = optional(string, null)
    }), null)
  }))
  default = {}
}

variable "diagnostic_settings" {
  description = "  Manages a map of diagnostic settings on the CDN/front door profile. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.\n\n  - name - (Optional) The name of the diagnostic setting. One will be generated if not set, however this will not be unique if you want to create multiple diagnostic setting resources.\n  - log_categories - (Optional) A set of log categories to send to the log analytics workspace. Defaults to [].\n  - log_groups - (Optional) A set of log groups to send to the log analytics workspace. Defaults to [\"allLogs\"].\n  - metric_categories - (Optional) A set of metric categories to send to the log analytics workspace. Defaults to [\"AllMetrics\"].\n  - log_analytics_destination_type - (Optional) The destination type for the diagnostic setting. Possible values are Dedicated and AzureDiagnostics. Defaults to Dedicated.\n  - workspace_resource_id - (Optional) The resource ID of the log analytics workspace to send logs and metrics to.\n  - storage_account_resource_id - (Optional) The resource ID of the storage account to send logs and metrics to.\n  - event_hub_authorization_rule_resource_id - (Optional) The resource ID of the event hub authorization rule to send logs and metrics to.\n  - event_hub_name - (Optional) The name of the event hub. If none is specified, the default event hub will be selected.\n  - marketplace_partner_resource_id - (Optional) The full ARM resource ID of the Marketplace resource to which you would like to send Diagnostic LogsLogs.\n  Example Input:\n\n  terraform\n    diagnostic_settings = {\n      workspaceandstorage_diag = {\n        name                           = \"workspaceandstorage_diag\"\n        metric_categories              = [\"AllMetrics\"]\n        log_categories                 = [\"FrontDoorAccessLog\", \"FrontDoorHealthProbeLog\", \"FrontDoorWebApplicationFirewallLog\"]\n        log_groups                     = [] #must explicitly set since log_groups defaults to [\"allLogs\"]\n        log_analytics_destination_type = \"Dedicated\"\n        workspace_resource_id          = azurerm_log_analytics_workspace.workspace.id\n        storage_account_resource_id    = azurerm_storage_account.storage.id\n        #marketplace_partner_resource_id          = \"/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{partnerResourceProvider}/{partnerResourceType}/{partnerResourceName}\"\n      }\n      eventhub_diag = {\n        name                                     = \"eventhubforwarding\"\n        log_groups                               = [\"allLogs\", \"Audit\"] # you can set either log_categories or log_groups.\n        metric_categories                        = [\"AllMetrics\"]\n        event_hub_authorization_rule_resource_id = azurerm_eventhub_namespace_authorization_rule.example.id\n        event_hub_name                           = azurerm_eventhub_namespace.eventhub_namespace.name\n      }\n    }\n  \n"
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
  type        = bool
  default     = true
}

variable "front_door_custom_domains" {
  description = "  Manages a map of Front Door (standard/premium) Custom Domains.\n\n  - name - (Required) The name which should be used for this Front Door Custom Domain.\n  - dns_zone_id - (Optional) The ID of the Azure DNS Zone which should be used for this Front Door Custom Domain.\n  - host_name - (Required) The host name of the domain. The host_name field must be the FQDN of your domain.\n  - tls - (Required) A tls block as defined below : -\n    - certificate_type - (Optional) Defines the source of the SSL certificate. Possible values include 'CustomerCertificate' and 'ManagedCertificate'. Defaults to 'ManagedCertificate'.\n    - cdn_frontdoor_secret_key - (Optional) Key of the Front Door Secret object. This is required when certificate_type is 'CustomerCertificate'.\n  Example Input:\n\n  terraform\n  front_door_custom_domains = {\n    contoso1_key = {\n        name        = \"contoso1\"\n        dns_zone_id = azurerm_dns_zone.dnszone.id\n        host_name   = \"contoso1.fabrikam.com\"\n        tls = {\n          certificate_type    = \"ManagedCertificate\"\n          cdn_frontdoor_secret_key = \"Secret1_key\"\n        }\n      }\n    }\n  \n"
  type = map(object({
    name        = string
    dns_zone_id = optional(string, null)
    host_name   = string
    tls = object({
      certificate_type         = optional(string, "ManagedCertificate")
      cdn_frontdoor_secret_key = optional(string, null)
    })
  }))
  default = {}
}

variable "front_door_endpoints" {
  description = "  Manages a map of Front Door (standard/premium) Endpoints.\n\n  - name - (Required) The name which should be used for this Front Door Endpoint.\n  - enabled - (Optional) Specifies if this Front Door Endpoint is enabled? Defaults to true.\n  - tags - (Optional) Specifies a mapping of tags which should be assigned to the Front Door Endpoint.\n  Example Input:\n\n  terraform\n  front_door_endpoints = {\n    ep1_key = {\n        name = \"ep1-ex\"\n        enabled = true\n        tags = {\n          environment = \"avm-demo\"\n        }\n      }\n    }\n  \n"
  type = map(object({
    name    = string
    enabled = optional(bool, true)
    tags    = optional(map(any))
  }))
  default = {}
}

variable "front_door_firewall_policies" {
  description = "  Manages a map of Front Door (standard/premium) Firewall Policies.\n\n  - name - (Required) The name which should be used for this Front Door Security Policy. Possible values must not be an empty string.\n  - resource_group_name - (Required) The name of the resource group. Changing this forces a new resource to be created.\n  - sku_name - (Required) The sku's pricing tier for this Front Door Firewall Policy. Possible values include 'Standard_AzureFrontDoor' or 'Premium_AzureFrontDoor'.\n  - enabled - (Optional) Is the Front Door Firewall Policy enabled? Defaults to true.\n  - mode - (Required) The Front Door Firewall Policy mode. Possible values are 'Detection', 'Prevention'.\n  - request_body_check_enabled - (Optional) Should policy managed rules inspect the request body content? Defaults to true.\n  - redirect_url - (Optional) If action type is redirect, this field represents redirect URL for the client.\n  - custom_block_response_status_code - (Optional) If a custom_rule block's action type is block, this is the response status code. Possible values are 200, 403, 405, 406, or 429.\n  - custom_block_response_body - (Optional) If a custom_rule block's action type is block, this is the response body. The body must be specified in base64 encoding.\n  - custom_rules - (Optional) One or more custom_rule blocks as defined below.\n    - name - (Required) Gets name of the resource that is unique within a policy. This name can be used to access the resource.\n    - action - (Required) The action to perform when the rule is matched. Possible values are 'Allow', 'Block', 'Log', or 'Redirect'.\n    - enabled - (Optional) Is the rule is enabled or disabled? Defaults to true.\n    - priority - (Optional) The priority of the rule. Rules with a lower value will be evaluated before rules with a higher value. Defaults to 1.\n    - type - (Required) The type of rule. Possible values are MatchRule or RateLimitRule.\n    - rate_limit_duration_in_minutes - (Optional) The rate limit duration in minutes. Defaults to 1.\n    - rate_limit_threshold - (Optional) The rate limit threshold. Defaults to 10.\n    - match_conditions - (Optional) One or more match_condition block defined below. Can support up to 10 match_condition blocks.\n      - match_variable - (Required) The request variable to compare with. Possible values are Cookies, PostArgs, QueryString, RemoteAddr, RequestBody, RequestHeader, RequestMethod, RequestUri, or SocketAddr.\n      - match_values - (Required) Up to 600 possible values to match. Limit is in total across all match_condition blocks and match_values arguments. String value itself can be up to 256 characters in length.\n      - operator - (Required) Comparison type to use for matching with the variable value. Possible values are Any, BeginsWith, Contains, EndsWith, Equal, GeoMatch, GreaterThan, GreaterThanOrEqual, IPMatch, LessThan, LessThanOrEqual or RegEx.\n      - selector - (Optional) Match against a specific key if the match_variable is QueryString, PostArgs, RequestHeader or Cookies\n      - negation_condition - (Optional) Should the result of the condition be negated.\n      - transforms - (Optional) Up to 5 transforms to apply. Possible values are Lowercase, RemoveNulls, Trim, Uppercase, URLDecode or URLEncode.\n  - managed_rules -  (Optional) One or more managed_rule blocks as defined below.\n    - type - (Required) The name of the managed rule to use with this resource. Possible values include DefaultRuleSet, Microsoft_DefaultRuleSet, BotProtection or Microsoft_BotManagerRuleSet.\n    - version - (Required) The version of the managed rule to use with this resource. Possible values depends on which DRS type you are using, for the DefaultRuleSet type the possible values include 1.0 or preview-0.1. For Microsoft_DefaultRuleSet the possible values include 1.1, 2.0 or 2.1. For BotProtection the value must be preview-0.1 and for Microsoft_BotManagerRuleSet the value must be 1.0.\n    - action - (Required) The action to perform for all DRS rules when the managed rule is matched or when the anomaly score is 5 or greater depending on which version of the DRS you are using. Possible values include Allow, Log, Block, and Redirect.\n    - exclusion - (Optional) One or more exclusion blocks as defined below: -\n      - match_variable - (Required) The variable type to be excluded. Possible values are QueryStringArgNames, RequestBodyPostArgNames, RequestCookieNames, RequestHeaderNames, RequestBodyJsonArgNames.\n      - operator - (Required) Comparison operator to apply to the selector when specifying which elements in the collection this exclusion applies to. Possible values are: Equals, Contains, StartsWith, EndsWith, EqualsAny.\n      - selector - (Required) Selector for the value in the match_variable attribute this exclusion applies to.\n    - overrides - (Optional) One or more override blocks as defined below: -\n      - rule_group_name - (Required) The managed rule group to override.\n      - exclusions - (Optional) One or more exclusion blocks as defined below: -\n        - match_variable - (Required) The variable type to be excluded. Possible values are QueryStringArgNames, RequestBodyPostArgNames, RequestCookieNames, RequestHeaderNames, RequestBodyJsonArgNames.\n        - operator - (Required) Comparison operator to apply to the selector when specifying which elements in the collection this exclusion applies to. Possible values are: Equals, Contains, StartsWith, EndsWith, EqualsAny.\n        - selector - (Required) Selector for the value in the match_variable attribute this exclusion applies to.\n      - rules - (Optional) One or more rule blocks as defined below. If none are specified, all of the rules in the group will be disabled: -\n        - rule_id - (Required) Identifier for the managed rule.\n        - action - (Required) The action to be applied when the managed rule matches or when the anomaly score is 5 or greater. Possible values for DRS 1.1 and below are Allow, Log, Block, and Redirect. For DRS 2.0 and above the possible values are Log or AnomalyScoring.\n        - enabled - (Optional) Is the managed rule override enabled or disabled. Defaults to false.\n        - exclusions - (Optional) One or more exclusion blocks as defined below: -\n          - match_variable - (Required) The variable type to be excluded. Possible values are QueryStringArgNames, RequestBodyPostArgNames, RequestCookieNames, RequestHeaderNames, RequestBodyJsonArgNames.\n          - operator - (Required) Comparison operator to apply to the selector when specifying which elements in the collection this exclusion applies to. Possible values are: Equals, Contains, StartsWith, EndsWith, EqualsAny.\n          - selector - (Required) Selector for the value in the match_variable attribute this exclusion applies to.\n  - tags - (Optional) A mapping of tags to assign to the Front Door Firewall Policy.\n  /*\n  Example Input:\n\n  terraform\n  front_door_firewall_policies = {\n      fd_waf1_key = {\n      name                              = \"examplecdnfdwafpolicy1\"\n      resource_group_name               = azurerm_resource_group.this.name\n      sku_name                          = \"Premium_AzureFrontDoor\" # Ensure SKU_name for WAF is similar to SKU_name for front door profile.\n      enabled                           = true\n      mode                              = \"Prevention\"\n      redirect_url                      = \"https://www.contoso.com\"\n      custom_block_response_status_code = 405\n      custom_block_response_body        = \"PGh0bWw+CjxoZWFkZXI+PHRpdGxlPkhlbGxvPC90aXRsZT48L2hlYWRlcj4KPGJvZHk+CkhlbGxvIHdvcmxkCjwvYm9keT4KPC9odG1sPg==\"\n\n      custom_rules = {\n        cr1 = {\n          name                           = \"Rule1\"\n          enabled                        = true\n          priority                       = 1\n          rate_limit_duration_in_minutes = 1\n          rate_limit_threshold           = 10\n          type                           = \"MatchRule\"\n          action                         = \"Block\"\n          match_conditions = {\n            m1 = {\n              match_variable     = \"RemoteAddr\"\n              operator           = \"IPMatch\"\n              negation_condition = false\n              match_values       = [\"10.0.1.0/24\", \"10.0.0.0/24\"]\n            }\n          }\n        }\n\n        cr2 = {\n          name                           = \"Rule2\"\n          enabled                        = true\n          priority                       = 2\n          rate_limit_duration_in_minutes = 1\n          rate_limit_threshold           = 10\n          type                           = \"MatchRule\"\n          action                         = \"Block\"\n          match_conditions = {\n            match_condition1 = {\n              match_variable     = \"RemoteAddr\"\n              operator           = \"IPMatch\"\n              negation_condition = false\n              match_values       = [\"192.168.1.0/24\"]\n            }\n\n            match_condition2 = {\n              match_variable     = \"RequestHeader\"\n              selector           = \"UserAgent\"\n              operator           = \"Contains\"\n              negation_condition = false\n              match_values       = [\"windows\"]\n              transforms         = [\"Lowercase\", \"Trim\"]\n            }\n          }\n        }\n      }\n      managed_rules = {\n        mr1 = {\n          type    = \"Microsoft_DefaultRuleSet\"\n          version = \"2.1\"\n          action  = \"Log\"\n          exclusions = {\n            exclusion1 = {\n              match_variable = \"QueryStringArgNames\"\n              operator       = \"Equals\"\n              selector       = \"not_suspicious\"\n            }\n          }\n          overrides = {\n            override1 = {\n              rule_group_name = \"PHP\"\n              rule = {\n                rule1 = {\n                  rule_id = \"933100\"\n                  enabled = false\n                  action  = \"Log\"\n                }\n              }\n            }\n            override2 = {\n              rule_group_name = \"SQLI\"\n              exclusions = {\n                exclusion1 = {\n                  match_variable = \"QueryStringArgNames\"\n                  operator       = \"Equals\"\n                  selector       = \"really_not_suspicious\"\n                }\n              }\n              rules = {\n                rule1 = {\n                  rule_id = \"942200\"\n                  action  = \"Log\"\n                  exclusions = {\n                    exclusion1 = {\n                      match_variable = \"QueryStringArgNames\"\n                      operator       = \"Equals\"\n                      selector       = \"innocent\"\n                    }\n                  }\n                }\n              }\n            }\n          }\n        }\n\n        mr2 = {\n          type    = \"Microsoft_BotManagerRuleSet\"\n          version = \"1.0\"\n          action  = \"Log\"\n        }\n      }\n    }\n  }\n  \n"
  type = map(object({
    name                              = string
    resource_group_name               = string
    sku_name                          = string
    enabled                           = optional(bool, true)
    mode                              = string
    request_body_check_enabled        = optional(bool, true)
    redirect_url                      = optional(string)
    custom_block_response_status_code = optional(number)
    custom_block_response_body        = optional(string)
    custom_rules = optional(map(object({
      name                           = string
      enabled                        = optional(bool, true)
      priority                       = optional(number, 1)
      rate_limit_duration_in_minutes = optional(number, 1)
      rate_limit_threshold           = optional(number, 10)
      type                           = string
      action                         = string
      match_conditions = map(object({
        match_variable     = string
        operator           = string
        negation_condition = optional(bool)
        match_values       = list(string)
        selector           = optional(string)
        transforms         = optional(list(string))
      }))
    })), {})
    managed_rules = optional(map(object({
      type    = string
      version = string
      action  = string
      exclusions = optional(map(object({
        match_variable = string
        operator       = string
        selector       = optional(string)
      })), {})
      overrides = optional(map(object({
        rule_group_name = string
        exclusions = optional(map(object({
          match_variable = string
          operator       = string
          selector       = optional(string)
        })), {})
        rules = optional(map(object({
          rule_id = string
          action  = string
          enabled = optional(bool, false)
          exclusions = optional(map(object({
            match_variable = string
            operator       = string
            selector       = optional(string)
          })), {})
        })), {})
      })), {})
    })), {})
    tags = optional(map(any))
  }))
  default = {}
}

variable "front_door_origin_groups" {
  description = "  Manages a map of Front Door (standard/premium) Origin groups.\n\n  - name - (Required) The name which should be used for this Front Door Origin Group.\n  - load_balancing - (Required) A load_balancing block as defined below:-\n      - additional_latency_in_milliseconds - (Optional) Specifies the additional latency in milliseconds for probes to fall into the lowest latency bucket. Possible values are between 0 and 1000 milliseconds (inclusive). Defaults to 50\n      - sample_size - (Optional) Specifies the number of samples to consider for load balancing decisions. Possible values are between 0 and 255 (inclusive). Defaults to 4.\n      - successful_samples_required - (Optional) Specifies the number of samples within the sample period that must succeed. Possible values are between 0 and 255 (inclusive). Defaults to 3.\n  - health_probe - (Optional) A health_probe block as defined below:-\n      - protocol - (Required) Specifies the protocol to use for health probe. Possible values are Http and Https.\n      - interval_in_seconds - (Required) Specifies the number of seconds between health probes. Possible values are between 5 and 31536000 seconds (inclusive).\n      - request_type - (Optional) Specifies the type of health probe request that is made. Possible values are GET and HEAD. Defaults to HEAD.\n      - path - (Optional) Specifies the path relative to the origin that is used to determine the health of the origin. Defaults to /.\n  - session_affinity_enabled - (Optional) Specifies whether session affinity should be enabled on this host. Defaults to true.\n  Example Input:\n\n  terraform\n  front_door_origin_groups = {\n    og1_key = {\n      name = \"og1\"\n      health_probe = {\n        hp1 = {\n          interval_in_seconds = 240\n          path                = \"/healthProbe\"\n          protocol            = \"Https\"\n          request_type        = \"HEAD\"\n        }\n      }\n      load_balancing = {\n        lb1 = {\n          additional_latency_in_milliseconds = 0\n          sample_size                        = 16\n          successful_samples_required        = 3\n        }\n      }\n      session_affinity_enabled = false\n    }\n  }\n  \n"
  type = map(object({
    name = string
    health_probe = optional(map(object({
      interval_in_seconds = number
      path                = optional(string, "/")
      protocol            = string
      request_type        = optional(string, "HEAD")
    })), {})
    load_balancing = map(object({
      additional_latency_in_milliseconds = optional(number, 50)
      sample_size                        = optional(number, 4)
      successful_samples_required        = optional(number, 3)
    }))
    session_affinity_enabled = optional(bool, true)
  }))
  default = {}
}

variable "front_door_origins" {
  description = "  Manages a map of Front Door (standard/premium) Origins.\n\n  - name - (Required) The name which should be used for this Front Door Origin.\n  - origin_group_key - (Required) The key of the origin group to which this origin belongs.\n  - host_name - (Required) The IPv4 address, IPv6 address or Domain name of the Origin.\n  - certificate_name_check_enabled - (Required) Specifies whether certificate name checks are enabled for this origin.\n  - enabled - (Optional) Should the origin be enabled? Possible values are true or false. Defaults to true.\n  - http_port - (Optional) The value of the HTTP port. Must be between 1 and 65535. Defaults to 80\n  - https_port - (Optional) The value of the HTTPS port. Must be between 1 and 65535. Defaults to 443.\n  - origin_host_header - (Optional) The host header value (an IPv4 address, IPv6 address or Domain name) which is sent to the origin with each request. If unspecified the hostname from the request will be used.\n  - priority - (Optional) Priority of origin in given origin group for load balancing. Higher priorities will not be used for load balancing if any lower priority origin is healthy. Must be between 1 and 5 (inclusive). Defaults to 1.\n  - weight - (Optional) The weight of the origin in a given origin group for load balancing. Must be between 1 and 1000. Defaults to 500.\n  - private_link - (Optional) A private_link block as defined below:-\n      - request_message - (Optional) Specifies the request message that will be submitted to the private_link_target_id when requesting the private link endpoint connection. Values must be between 1 and 140 characters in length. Defaults to Access request for CDN FrontDoor Private Link Origin.\n      - target_type - (Optional) Specifies the type of target for this Private Link Endpoint. Possible values are blob, blob_secondary, web, sites, Gateway, managedEnvironments and web_secondary.\n      - location - (Required) Specifies the location where the Private Link resource should exist. Changing this forces a new resource to be created.\n      - private_link_target_id - (Required) Specifies the ID of the Private Link resource to connect to.\n\n  Example Input:\n\n  terraform\n  front_door_origins = {\n      origin1_key = {\n        name                           = \"origin1\"\n        origin_group_key               = \"og1_key\"\n        enabled                        = true\n        certificate_name_check_enabled = true\n        host_name                      = replace(replace(azurerm_storage_account.storage.primary_blob_endpoint, \"https://\", \"\"), \"/\", \"\")\n        http_port                      = 80\n        https_port                     = 443\n        host_header                    = replace(replace(azurerm_storage_account.storage.primary_blob_endpoint, \"https://\", \"\"), \"/\", \"\")\n        priority                       = 1\n        weight                         = 1\n        private_link = {\n          pl = {\n            request_message        = \"Please approve this private link connection\"\n            target_type            = \"blob\"\n            location               = azurerm_storage_account.storage.location\n            private_link_target_id = azurerm_storage_account.storage.id\n          }\n        }\n      }\n    }\n  \n"
  type = map(object({
    name                           = string
    origin_group_key               = string
    host_name                      = string
    certificate_name_check_enabled = string
    enabled                        = optional(bool, true)
    http_port                      = optional(number, 80)
    https_port                     = optional(number, 443)
    host_header                    = optional(string, null)
    priority                       = optional(number, 1)
    weight                         = optional(number, 500)
    private_link = optional(map(object({
      request_message        = string
      target_type            = optional(string, null)
      location               = string
      private_link_target_id = string
    })), null)
  }))
  default = {}
}

variable "front_door_routes" {
  description = "  Manages a map of Front Door (standard/premium) Routes.\n\n  - name - (Required) The name which should be used for this Front Door Route. Valid values must begin with a letter or number, end with a letter or number and may only contain letters, numbers and hyphens with a maximum length of 90 characters.\n  - origin_group_key - (Required) The key of the origin group to associate the route with.\n  - origin_keys - (Required) The list of the keys of the origins to associate the route with.\n  - endpoint_key - (Required) The key of the endpoint to associate the route with.\n  - forwarding_protocol - (Optional) The Protocol that will be use when forwarding traffic to backends. Possible values are 'HttpOnly', 'HttpsOnly' or 'MatchRequest'. Defaults to 'MatchRequest'.\n  - patterns_to_match - (Required) The route patterns of the rule.\n  - supported_protocols - (Required) One or more Protocols supported by this Front Door Route. Possible values are 'Http' or 'Https'.\n  - https_redirect_enabled - (Optional) Automatically redirect HTTP traffic to HTTPS traffic? Possible values are true or false. Defaults to true.\n  - link_to_default_domain - (Optional) Should this Front Door Route be linked to the default endpoint? Possible values include true or false. Defaults to true.\n  - custom_domain_keys - (Optional) The list of the keys of the custom domains to associate the route with.\n  - enabled - (Optional) Should the route be enabled? Possible values are true or false. Defaults to true.\n  - rule_set_names - (Optional) The list of the names of the rule sets to associate the route with.\n  - cdn_frontdoor_origin_path - (Optional) The path to the origin. Defaults to null.\n  - cache - (Optional) A cache block as defined below:-\n      - query_string_caching_behavior - (Optional) Defines how the Front Door Route will cache requests that include query strings. Possible values include 'IgnoreQueryString', 'IgnoreSpecifiedQueryStrings', 'IncludeSpecifiedQueryStrings' or 'UseQueryString'. Defaults to 'IgnoreQueryString'.\n      - query_strings - (Optional) Query strings to include or ignore.\n      - compression_enabled - (Optional) Is content compression enabled? Possible values are true or false. Defaults to false.\n      - content_types_to_compress - (Optional) A list of one or more Content types (formerly known as MIME types) to compress. Possible values include 'application/eot', 'application/font', 'application/font-sfnt', 'application/javascript', 'application/json', 'application/opentype', 'application/otf', 'application/pkcs7-mime', 'application/truetype', 'application/ttf', 'application/vnd.ms-fontobject', 'application/xhtml+xml', 'application/xml', 'application/xml+rss', 'application/x-font-opentype', 'application/x-font-truetype', 'application/x-font-ttf', 'application/x-httpd-cgi', 'application/x-mpegurl', 'application/x-opentype', 'application/x-otf', 'application/x-perl', 'application/x-ttf', 'application/x-javascript', 'font/eot', 'font/ttf', 'font/otf', 'font/opentype', 'image/svg+xml', 'text/css', 'text/csv', 'text/html', 'text/javascript', 'text/js', 'text/plain', 'text/richtext', 'text/tab-separated-values', 'text/xml', 'text/x-script', 'text/x-component' or 'text/x-java-source'.\n  Example Input:\n\n  terraform\n  front_door_routes = {\n    route1_key = {\n      name                   = \"route1\"\n      endpoint_key           = \"ep1_key\"\n      origin_group_key       = \"og1_key\"\n      origin_keys            = [\"origin1_key\"]\n      https_redirect_enabled = true\n      custom_domain_keys     = [\"cd1_key\"]\n      patterns_to_match      = [\"/*\"]\n      supported_protocols    = [\"Http\", \"Https\"]\n      rule_set_names         = [\"ruleset1\"]\n      cache = {\n        cache1 = {\n          query_string_caching_behavior = \"IgnoreSpecifiedQueryStrings\"\n          query_strings                 = [\"account\", \"settings\"]\n          compression_enabled           = true\n          content_types_to_compress     = [\"text/html\", \"text/javascript\", \"text/xml\"]\n        }\n      }\n    }\n  }\n  \n"
  type = map(object({
    name                      = string
    origin_group_key          = string
    origin_keys               = list(string)
    endpoint_key              = string
    forwarding_protocol       = optional(string, "HttpsOnly")
    supported_protocols       = list(string)
    patterns_to_match         = list(string)
    link_to_default_domain    = optional(bool, true)
    https_redirect_enabled    = optional(bool, true)
    custom_domain_keys        = optional(list(string), [])
    enabled                   = optional(bool, true)
    rule_set_names            = optional(list(string))
    cdn_frontdoor_origin_path = optional(string, null)
    cache = optional(map(object({
      query_string_caching_behavior = optional(string, "IgnoreQueryString")
      query_strings                 = optional(list(string))
      compression_enabled           = optional(bool, false)
      content_types_to_compress     = optional(list(string))
    })), {})
  }))
  default = {}
}

variable "front_door_rule_sets" {
  description = "  Manages Front Door (standard/premium) Rule Sets.. The following properties can be specified:\n  - name - (Required) The name which should be used for this Front Door Rule Set.\n"
  type        = set(string)
  default     = []
}

variable "front_door_rules" {
  description = "  Manages a map of Front Door (standard/premium) Rules. The following properties can be specified:\n\n  - name - (Required) The name which should be used for this Front Door Rule.\n  - order - (Required) The order in which the rule should be applied. The order value should be sequential and begin at 1(e.g. 1, 2, 3\u2026). A Front Door Rule with a lesser order value will be applied before a rule with a greater order value.\n  - origin_group_key - (Required) The origin group key to associate the rule with.\n  - rule_set_name - (Required) The name of the rule set to associate the rule with.\n  - behavior_on_match - (Optional) The behavior when a rule is matched. Possible values are 'Continue' or 'Stop'. Defaults to 'Continue'.\n  - actions - (Required) An actions block as defined below:-\n    - url_rewrite_actions - (Optional) A url_rewrite_actions block as defined below:-\n      - source_pattern - (Required) The source pattern to match. For example, to match all URL paths use a forward slash \"/\" as the source pattern value.\n      - destination - (Required) The destination to rewrite to. The destination path overwrites the source pattern.\n      - preserve_unmatched_path - (Optional) Should the unmatched path be preserved? Possible values are true or false. Defaults to false.\n    - url_redirect_actions - (Optional) A url_redirect_actions block as defined below:-\n      - redirect_type - (Required) The type of redirect. Possible values are 'Moved', 'Found', 'TemporaryRedirect', 'PermanentRedirect' or 'SeeOther'.\n      - destination_hostname - (Required) The destination hostname to redirect to.The value must be a string between 0 and 2048 characters in length, leave blank to preserve the incoming host.\n      - redirect_protocol - (Optional) The protocol to use for the redirect. Possible values are 'Http' ,'Https' or 'MatchRequest'. Defaults to 'Https'.\n      - destination_path - (Optional) The destination path to redirect to. Defaults to \"\". The value must be a string and include the leading /, leave blank to preserve the incoming path.\n      - query_string - (Optional) The query string to use for the redirect. The value must be in the <key>=<value> or <key>={action_server_variable} format and must not include the leading ?, leave blank to preserve the incoming query string. Maximum allowed length for this field is 2048 characters. Defaults to \"\".\n      - destination_fragment - (Optional) The destination fragment to use for the redirect. The value must be a string between 0 and 1024 characters in length, leave blank to preserve the incoming fragment. Defaults to \"\".\n    - route_configuration_override_actions - (Optional) A route_configuration_override_actions block as defined below:-\n      - set_origin_groupid - (Required) Should the origin group ID be set? Possible values are true or false.\n      - cache_duration - (Optional) The cache duration. Must be in the format d.HH:MM:SS (365.23:59:59).  If the desired maximum cache duration is less than 1 day then the maximum cache duration should be specified in the HH:MM:SS format(e.g. 23:59:59).\n      - forwarding_protocol - (Optional) The forwarding protocol. Possible values are 'HttpOnly', 'HttpsOnly' or 'MatchRequest'. Defaults to 'HttpsOnly'.\n      - query_string_caching_behavior - (Optional) The query string caching behavior. Possible values are 'IgnoreQueryString', 'IgnoreSpecifiedQueryStrings', 'IncludeSpecifiedQueryStrings' or 'UseQueryString'.\n      - query_string_parameters - (Optional) The query string parameters to use.\n      - compression_enabled - (Optional) Is compression enabled? Possible values are true or false. Defaults to false.\n      - cache_behavior - (Optional) The cache behavior. Possible values include 'HonorOrigin', 'OverrideAlways', 'OverrideIfOriginMissing' or 'Disabled'.\n    - response_header_actions - (Optional) A response_header_actions block as defined below:-\n      - header_action - (Required) The header action to perform on the specified 'header_name'. Possible values are 'Append', 'Delete' or 'Overwrite'.\n      - header_name - (Required) The name of the header to modify.\n      - value - (Optional) The value to set the header to. The value is required if the header_action is set to 'Append' or 'Overwrite'.\n    - request_header_actions - (Optional) A request_header_actions block as defined below:-\n      - header_action - (Required) The header action to perform on the specified 'header_name'. Possible values are 'Append', 'Delete' or 'Overwrite'.\n      - header_name - (Required) The name of the header to modify.\n      - value - (Optional) The value to set the header to. The value is required if the header_action is set to 'Append' or 'Overwrite'.\n  - conditions - (Optional) A conditions block as defined below:-\n    - remote_address_conditions - (Optional) A remote_address_conditions block as defined below:-\n      - operator - (Optional) The operator to use when matching the remote address. Possible values are 'Any', 'IPMatch' or 'GeoMatch'. Use the 'negate_condition' to specify Not 'GeoMatch' or Not 'IPMatch'. Defaults to 'IPMatch'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) The values to match against. For the IP Match or IP Not Match operators: specify one or more IP address ranges. If multiple IP address ranges are specified, they're evaluated using OR logic. For the Geo Match or Geo Not Match operators: specify one or more locations using their country code.\n    - request_method_conditions - (Optional) A request_method_conditions block as defined below:-\n      - match_values - (Required) The values to match against. Possible values include 'GET', 'POST', 'PUT', 'DELETE', 'HEAD', 'OPTIONS' or 'TRACE'. If multiple values are specified, they're evaluated using OR logic.\n      - operator - (Optional) The operator to use when matching the request method. Defaults to 'Equal'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n    - query_string_conditions - (Optional) A query_string_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the query string. Possible values are 'BeginsWith', 'Contains', 'EndsWith', 'Equal' or 'LessThan'. Defaults to 'Equal'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - post_args_conditions - (Optional) A post_args_conditions block as defined below:-\n      - post_args_name - (Required) The name of the post args to match against.\n      - operator - (Required) The operator to use when matching the post args. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - request_uri_conditions - (Optional) A request_uri_conditions block: -\n      - operator - (Required) The operator to use when matching the request URI. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - request_header_conditions - (Optional) A request_header_conditions block as defined below:-\n      - header_name - (Required) The name of the header to match against.\n      - operator - (Required) The operator to use when matching the request header. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - request_body_conditions - (Optional) A request_body_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the request body. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - match_values - (Required) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - request_scheme_conditions - (Optional) A request_scheme_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the request scheme. Defaults to 'Equal'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) The requests protocol to match. Possible values include 'HTTP' or 'HTTPS'.\n    - url_path_conditions - (Optional) A url_path_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the URL path. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - url_file_extension_conditions - (Optional) A url_file_extension_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the URL file extension. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Required) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - url_filename_conditions - (Optional) A url_filename_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the URL filename. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - http_version_conditions - (Optional) A http_version_conditions block as defined below:-\n      - operator - (Optional) The operator to use when matching the HTTP version. Defaults to 'Equal'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Required) What HTTP version should this condition match? Possible values 2.0, 1.1, 1.0 or 0.9.\n    - cookies_conditions - (Optional) A cookies_conditions block as defined below:-\n      - cookie_name - (Required) The name of the cookie to match against.\n      - operator - (Required) The operator to use when matching the cookie. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n    - is_device_conditions - (Optional) A is_device_conditions block as defined below:-\n      - operator - (Optional) The operator to use when matching the device. Defaults to 'Equal'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) Which device should this rule match on? Possible values 'Mobile' or 'Desktop'.\n    - socket_address_conditions - (Optional) A socket_address_conditions block as defined below:-\n      - operator - (Optional) The operator to use when matching the socket address. Possible values are 'Any' or 'IPMatch' . Use the 'negate_condition' to specify Not 'IPMatch'. Defaults to 'IPMatch'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) Specify one or more IP address ranges. If multiple IP address ranges are specified, they're evaluated using OR logic.\n    - client_port_conditions - (Optional) A client_port_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the client port. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. If multiple values are specified, they're evaluated using OR logic.\n    - server_port_conditions - (Optional) A server_port_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the server port. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n      - match_values - (Optional) One or more string or integer values(e.g. \"1\") representing the value of the POST argument to match. Possible values include '80' or '443'. If multiple values are specified, they're evaluated using OR logic.\n    - host_name_conditions - (Optional) A host_name_conditions block as defined below:-\n      - operator - (Required) The operator to use when matching the host name. Possible values are 'Any', 'BeginsWith', 'Contains', 'EndsWith', 'Equal', 'LessThan', 'LessThanOrEqual', 'GreaterThan', 'greaterThanOrEqual' or 'RegEx'.\n      - match_values - (Optional) A list of one or more string values representing the value of the request hostname to match. If multiple values are specified, they're evaluated using OR logic.\n      - transforms - (Optional) The transforms to apply to the match values. Possible values include 'Lowercase', 'RemoveNulls', 'Trim', 'Uppercase', 'UrlDecode' or 'UrlEncode'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n    - ssl_protocol_conditions - (Optional) A ssl_protocol_conditions block as defined below:-\n      - match_values - (Required) The values to match against. Possible values include 'TLSv1', 'TLSv1.1' and 'TLSv1.2'.  'TLSv1.3' support yet to be included in terraform.\n      - operator - (Optional) The operator to use when matching the SSL protocol. Defaults to 'Equal'.\n      - negate_condition - (Optional) Should the condition be negated? Possible values are true or false. Defaults to false.\n\n  Example Input:\n\n  terraform\n  front_door_rules = {\n    rule1_key = {\n      name              = \"examplerule1\"\n      order             = 1\n      behavior_on_match = \"Continue\"\n      rule_set_name     = \"ruleset1\"\n      origin_group_key  = \"og1_key\"\n      actions = {\n\n        url_rewrite_actions = [{\n          source_pattern          = \"/\"\n          destination             = \"/index3.html\"\n          preserve_unmatched_path = false\n        }]\n        route_configuration_override_actions = [{\n          set_origin_groupid            = true\n          forwarding_protocol           = \"HttpsOnly\"\n          query_string_caching_behavior = \"IncludeSpecifiedQueryStrings\"\n          query_string_parameters       = [\"foo\", \"clientIp={client_ip}\"]\n          compression_enabled           = true\n          cache_behavior                = \"OverrideIfOriginMissing\"\n          cache_duration                = \"365.23:59:59\"\n        }]\n        response_header_actions = [{\n          header_action = \"Append\"\n          header_name   = \"headername\"\n          value         = \"/abc\"\n        }]\n        request_header_actions = [{\n          header_action = \"Append\"\n          header_name   = \"headername\"\n          value         = \"/abc\"\n        }]\n      }\n\n      conditions = {\n        remote_address_conditions = [{\n          operator         = \"IPMatch\"\n          negate_condition = false\n          match_values     = [\"10.0.0.0/23\"]\n        }]\n\n        query_string_conditions = [{\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"Query1\", \"Query2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n\n        request_header_conditions = [{\n          header_name      = \"headername\"\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"Header1\", \"Header2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n\n        request_body_conditions = [{\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"Body1\", \"Body2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n\n        request_scheme_conditions = [{ #request protocol\n          negate_condition = false\n          operator         = \"Equal\"\n          match_values     = [\"HTTP\"]\n        }]\n\n        url_path_conditions = [{\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"UrlPath1\", \"UrlPath2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n\n        url_file_extension_conditions = [{\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"ext1\", \"ext2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n\n        url_filename_conditions = [{\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"filename1\", \"filename2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n\n        http_version_conditions = [{\n          negate_condition = false\n          operator         = \"Equal\"\n          match_values     = [\"2.0\"]\n        }]\n\n        cookies_conditions = [{\n          cookie_name      = \"cookie\"\n          negate_condition = false\n          operator         = \"BeginsWith\"\n          match_values     = [\"cookie1\", \"cookie2\"]\n          transforms       = [\"Uppercase\"]\n        }]\n      }\n    }\n  }\n  \n"
  type = map(object({
    name              = string
    order             = number
    origin_group_key  = string
    rule_set_name     = string
    behavior_on_match = optional(string, "Continue")

    actions = object({
      url_rewrite_actions = optional(list(object({
        source_pattern          = string
        destination             = string
        preserve_unmatched_path = optional(bool, false)
      })), [])
      url_redirect_actions = optional(list(object({
        redirect_type        = string
        destination_hostname = string
        redirect_protocol    = optional(string, "Https")
        destination_path     = optional(string, "")
        query_string         = optional(string, "")
        destination_fragment = optional(string, "")
      })), [])
      route_configuration_override_actions = optional(list(object({
        set_origin_groupid            = bool
        cache_duration                = optional(string) # d.HH:MM:SS (365.23:59:59)
        forwarding_protocol           = optional(string, "HttpsOnly")
        query_string_caching_behavior = optional(string)
        query_string_parameters       = optional(list(string))
        compression_enabled           = optional(bool, false)
        cache_behavior                = optional(string)
      })), [])
      request_header_actions = optional(list(object({
        header_action = string
        header_name   = string
        value         = optional(string)
      })), [])
      response_header_actions = optional(list(object({
        header_action = string
        header_name   = string
        value         = optional(string)
      })), [])
    })
    conditions = optional(object({
      remote_address_conditions = optional(list(object({
        operator         = optional(string, "IPMatch")
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
      })), [])
      request_method_conditions = optional(list(object({
        match_values     = list(string)
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
      })), [])
      query_string_conditions = optional(list(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      })), [])
      post_args_conditions = optional(list(object({
        post_args_name   = string
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      })), [])
      request_uri_conditions = optional(list(object({
        operator         = string
        negate_condition = optional(bool)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      })), [])
      request_header_conditions = optional(list(object({
        header_name      = string
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      })), [])
      request_body_conditions = optional(list(object({
        operator         = string
        match_values     = list(string)
        negate_condition = optional(bool, false)
        transforms       = optional(list(string))
      })), [])
      request_scheme_conditions = optional(list(object({
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
      })), [])
      url_path_conditions = optional(list(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      })), [])
      url_file_extension_conditions = optional(list(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = list(string)
        transforms       = optional(list(string))
      })), [])
      url_filename_conditions = optional(list(object({
        operator         = string
        match_values     = optional(list(string))
        negate_condition = optional(bool, false)
        transforms       = optional(list(string))
      })), [])
      http_version_conditions = optional(list(object({
        operator         = optional(string, "Equal")
        match_values     = list(string)
        negate_condition = optional(bool, false)
      })), [])
      cookies_conditions = optional(list(object({
        cookie_name      = string
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
        transforms       = optional(list(string))
      })), [])
      is_device_conditions = optional(list(object({
        operator         = optional(string)
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
      })), [])
      socket_address_conditions = optional(list(object({
        operator         = optional(string, "IPMatch")
        negate_condition = optional(bool, false)
        match_values     = optional(list(string))
      })), [])
      client_port_conditions = optional(list(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = optional(list(number))
      })), [])
      server_port_conditions = optional(list(object({
        operator         = string
        negate_condition = optional(bool, false)
        match_values     = list(number)
      })), [])
      host_name_conditions = optional(list(object({
        operator         = string
        match_values     = optional(list(string))
        transforms       = optional(list(string))
        negate_condition = optional(bool, false)
      })), [])
      ssl_protocol_conditions = optional(list(object({
        match_values     = list(string)
        operator         = optional(string, "Equal")
        negate_condition = optional(bool, false)
      })), [])
    }))
  }))
  default = {}
}

variable "front_door_secrets" {
  description = "  Manages a map of Front Door (standard/premium) Secrets.\n\n  - name - (Required) The name which should be used for this Front Door Secret.\n  - key_vault_certificate_id - (Required) The ID of the Key Vault certificate resource to use.\n  Example Input:\n\n  terraform\n  front_door_secrets = {\n    secret1_key = {\n      name                     = \"Front-door-certificate\"\n      key_vault_certificate_id = azurerm_key_vault_certificate.keyvaultcert.versionless_id\n    }\n  }\n  \n"
  type = map(object({
    name                     = string
    key_vault_certificate_id = string
  }))
  default = {}
}

variable "front_door_security_policies" {
  description = "  Manages a map of Front Door (standard/premium) Security Policies.\n\n  - name - (Required) The name which should be used for this Front Door Security Policy. Possible values must not be an empty string.\n  - firewall - (Required) An firewall block as defined below: -\n  - front_door_firewall_policy_key - (Required) the key of Front Door Firewall Policy that should be linked to this Front Door Security Policy.\n  - association - (Required) An association block as defined below:-\n  - domain_keys - (Optional) list of the domain keys to associate with the firewall policy. Provide either domain keys or endpoint keys or both.\n  - endpoint_keys - (Optional) list of the endpoint keys to associate with the firewall policy. Provide either domain keys or endpoint keys or both.\n  - patterns_to_match - (Required) The list of paths to match for this firewall policy. Possible value includes /*\n  Example Input:\n\n  terraform\n  front_door_security_policies = {\n    secpol1_key = {\n      name = \"firewallpolicyforep1cd1\"\n      firewall = {\n        front_door_firewall_policy_key = \"fd_waf1_key\"\n        association = {\n          endpoint_keys     = [\"ep1_key\"]\n          domain_keys       = [\"cd1_key\"]\n          patterns_to_match = [\"/*\"]\n        }\n      }\n    }\n  }\n  \n"
  type = map(object({
    name = string
    firewall = object({
      front_door_firewall_policy_key = string
      association = object({
        domain_keys       = optional(list(string), [])
        endpoint_keys     = optional(list(string), [])
        patterns_to_match = list(string)
      })
    })
  }))
  default = {}
}

variable "location" {
  description = "The Azure location used for telemetry and as the default location for legacy CDN endpoints."
  type        = string
  default     = ""
}

variable "lock" {
  description = "  Controls the Resource Lock configuration for this resource. The following properties can be specified:\n\n  - kind - (Required) The type of lock. Possible values are \\\"CanNotDelete\\\" and \\\"ReadOnly\\\".\n  - name - (Optional) The name of the lock. If not specified, a name will be generated based on the kind value. Changing this forces the creation of a new resource.\n  Example Input:\n\n  terraform\n  lock = {\n      name = \"lock-cdnprofile\"\n      kind = \"CanNotDelete\"\n  }\n  \n"
  type = object({
    kind = string
    name = optional(string, null)
  })
  default = null
}

variable "managed_identities" {
  description = "  Controls the Managed Identities configuration on this resource. The following properties can be specified:\n\n  - system_assigned - (Optional) Specifies if the System Assigned Managed Identity should be enabled.\n  - user_assigned_resource_ids - (Optional) Specifies a list of User Assigned Managed Identity resource IDs to be assigned to this resource.\n  Example Input:\n\n  terraform\n  managed_identities = {\n    system_assigned = true\n    user_assigned_resource_ids = [\n      azurerm_user_assigned_identity.identity_for_keyvault.id\n    ]\n  }\n  \n"
  type = object({
    system_assigned            = optional(bool, false)
    user_assigned_resource_ids = optional(set(string), [])
  })
  default = {}
}

variable "metric_alerts" {
  description = "  Manages a map of Metric Alerts to create on the cdn/Front door profile.\n\n  - name - (Required) The name of the metric alert.Changing this forces a new resource to be created.\n  - auto_mitigate - (Optional) If set to true, automatically mitigates the alert. Defaults to true.\n  - description - (Optional) The description of the metric alert.\n  - enabled - (Optional) If set to true, enables the metric alert. Defaults to true.\n  - frequency - (Optional) The frequency of the metric alert. Possible values are PT1M, PT5M, PT15M, PT30M and PT1H. Defaults to PT1M.\n  - severity - (Optional) The severity of the metric alert. Possible values are 0, 1, 2, 3 and 4. Defaults to 3.\n  - target_resource_type - (Optional) The type of the target resource. This is Required when using a Subscription as scope, a Resource Group as scope or Multiple Scopes.\n  - target_resource_location - (Optional) The location of the target resource. This is Required when using a Subscription as scope, a Resource Group as scope or Multiple Scopes.\n  - window_size - (Optional) The period of time that is used to monitor alert activity, represented in ISO 8601 duration format. This value must be greater than frequency. Possible values are PT1M, PT5M, PT15M, PT30M, PT1H, PT6H, PT12H and P1D. Defaults to PT5M.\n  - tags - (Optional) A map of tags to assign to the metric alert.\n  - actions - (Optional) A list of actions blocks as defined below:-\n    - action_group_id - (Required) The ID of the action group, can be sourced from the azurerm_monitor_action_group resource.\n    - webhook_properties - (Optional) A map of webhook properties.\n  - criterias - (Optional) A list of criterias blocks as defined below:-\n    - metric_namespace - (Required) The namespace of the metric.\n    - metric_name - (Required) The name of the metric.\n    - aggregation - (Required) The statistic that runs over the metric values. Possible values are Average, Count, Minimum, Maximum and Total.\n    - operator - (Required) The operator of the metric. Possible values are Equals, GreaterThan, GreaterThanOrEqual, LessThan and LessThanOrEqual.\n    - threshold - (Required) The criteria threshold value that activates the alert.\n    - skip_metric_validation - (Optional) If set to true, skips the validation of the metric. Defaults to false.\n    - dimensions - (Optional) A list of dimensions blocks as defined below:-\n      - name - (Required) The name of the dimension.\n      - operator - (Required) The operator of the dimension. Possible values are Include, Exclude and StartsWith.\n      - values - (Required) The values of the dimension.\n  - dynamic_criterias - (Optional) A list of dynamic_criteria blocks as defined below:-\n    - alert_sensitivity - (Required) The sensitivity of the alert. Possible values are Low, Medium and High.\n    - aggregation - (Required) The aggregation type of the metric. Possible values are Average, Count, Minimum, Maximum and Total.\n    - operator - (Required) The operator of the metric. Possible values are GreaterThan, LessThan, GreaterOrLessThan.\n    - dimension - (Optional) A list of dimension blocks as defined below:-\n      - name - (Required) The name of the dimension.\n      - operator - (Required) The operator of the dimension. Possible values are Include, Exclude and StartsWith.\n      - values - (Required) The values of the dimension.\n    - evaluation_failure_count - (Optional) The number of consecutive breaches of the threshold required to trigger an alert. Defaults to 4.\n    - evaluation_total_count - (Optional) The number of consecutive evaluations required to trigger an alert.The lookback time window is calculated based on the aggregation granularity (window_size) and the selected number of aggregated points. Defaults to 4.\n    - ignore_data_before - (Optional) The ISO8601 date from which to start learning the metric historical data and calculate the dynamic thresholds.\n    - metric_namespace - (Required) The namespace of the metric.\n    - metric_name - (Required) The name of the metric.\n    - skip_metric_validation - (Optional) If set to true, skips the validation of the metric. Defaults to false.\n  - application_insights_web_test_location_availability_criterias - (Optional) A list of application_insights_web_test_location_availability_criteria blocks as defined below:-\n    - component_id - (Required) The ID of the Application Insights component.\n    - failed_location_count - (Required) The number of failed locations.\n    - web_test_id - (Required) The ID of the web test.\n\n  Example Input:\n\n  terraform\n\n  metric_alerts = {\n    alert1 = {\n      name                = \"1st criterion\"\n      description         = \"Action will be triggered when ByteHitRatio is less than 90.\"\n      enabled             = false\n      frequency           = \"PT5M\"\n      severity            = 2\n      target_resource_type = \"Microsoft.Cdn/profiles\"\n      window_size         = \"PT30M\"\n      tags                = {\n        environment = \"AVM-Test\"\n      }\n      criterias = [{\n        metric_namespace = \"Microsoft.Cdn/profiles\"\n        metric_name      = \"ByteHitRatio\"\n        aggregation      = \"Average\"\n        operator         = \"LessThan\"\n        threshold        = 90\n      }]\n      actions = [{\n        action_group_id = azurerm_monitor_action_group.example.id\n      }]\n    }\n\n  \n"
  type = map(object({
    name = string
    criterias = optional(list(object({
      metric_namespace       = string
      metric_name            = string
      aggregation            = string # Possible values are Average, Count, Minimum, Maximum and Total
      operator               = string # Possible values are Equals, GreaterThan, GreaterThanOrEqual, LessThan and LessThanOrEqual
      threshold              = number
      skip_metric_validation = optional(bool, false)
      dimensions = optional(list(object({
        name     = string
        operator = string
        values   = list(string)
      })))
    })), [])
    actions = optional(list(object({
      action_group_id    = string
      webhook_properties = optional(map(string))
    })), [])
    dynamic_criterias = optional(list(object({
      alert_sensitivity = string # Possible values are 'Low', 'Medium' and 'High'
      aggregation       = string # Possible values are 'Average', 'Count', 'Minimum', 'Maximum' and 'Total'.
      operator          = string # Possible values are 'GreaterThan', 'LessThan', 'GreaterOrLessThan'.
      dimension = optional(list(object({
        name     = string
        operator = string # Possible values are 'Include', 'Exclude' and 'StartsWith'.
        values   = list(string)
      })), [])
      evaluation_failure_count = optional(number, 4)
      evaluation_total_count   = optional(number, 4)
      ignore_data_before       = optional(string) # The ISO8601 date from which to start learning the metric historical data and calculate the dynamic thresholds.
      metric_namespace         = string
      metric_name              = string
      skip_metric_validation   = optional(bool, false)
    })), [])
    application_insights_web_test_location_availability_criterias = optional(list(object({
      component_id          = string
      failed_location_count = number
      web_test_id           = string
    })), [])
    auto_mitigate            = optional(bool, true)
    description              = optional(string)
    enabled                  = optional(bool, true)
    frequency                = optional(string, "PT1M") # Possible values are PT1M, PT5M, PT15M, PT30M and PT1H
    severity                 = optional(number, 3)      # Possible values are 0, 1, 2, 3 and 4
    target_resource_type     = optional(string)         # This is Required when using a Subscription as scope, a Resource Group as scope or Multiple Scopes.
    target_resource_location = optional(string)         # This is Required when using a Subscription as scope, a Resource Group as scope or Multiple Scopes.
    window_size              = optional(string, "PT5M") # This value must be greater than 'frequency'. Possible values are PT1M, PT5M, PT15M, PT30M, PT1H, PT6H, PT12H and P1D
    tags                     = optional(map(string))
  }))
  default = {}
}

variable "name" {
  description = "The name of the CDN profile."
  type        = string
  default     = ""
}

variable "resource_group_name" {
  description = "The resource group where the resources will be deployed."
  type        = string
  default     = ""
}

variable "response_timeout_seconds" {
  description = "Specifies the maximum response timeout in seconds. Possible values are between 16 and 240 seconds (inclusive). Defaults to 120 seconds. "
  type        = number
  default     = 120
}

variable "role_assignments" {
  description = "  A map of role assignments to create on the cdn/Front door profile. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.\n\n  - role_definition_id_or_name - The ID or name of the role definition to assign to the principal.\n  - principal_id - The ID of the principal to assign the role to.\n  - description - (Optional) The description of the role assignment.\n  - skip_service_principal_aad_check - (Optional) If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.\n  - condition - (Optional) The condition which will be used to scope the role assignment.\n  - condition_version - (Optional) The version of the condition syntax. Leave as null if you are not using a condition, if you are then valid values are '2.0'.\n  - delegated_managed_identity_resource_id - (Optional) The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created. This field is only used in cross-tenant scenario.\n  - principal_type - (Optional) The type of the principal_id. Possible values are User, Group and ServicePrincipal. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.\n\n  > Note: only set skip_service_principal_aad_check to true if you are assigning a role to a service principal.\n  Example Input:\n\n  terraform\n  role_assignments = {\n    role_assignment_2 = {\n      role_definition_id_or_name       = \"Reader\"\n      principal_id                     = data.azurerm_client_config.current.object_id #\"125****-c***-4f**-**0d-******53b5**\"\n      description                      = \"Example role assignment 2 of reader role\"\n      skip_service_principal_aad_check = false\n      principal_type                   = \"ServicePrincipal\"\n      condition                        = \"@Resource[Microsoft.Storage/storageAccounts/blobServices/containers:ContainerName] StringEqualsIgnoreCase 'foo_storage_container'\"\n      condition_version                = \"2.0\"\n    }\n  }\n  \n"
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    description                            = optional(string, null)
    skip_service_principal_aad_check       = optional(bool, false) # Note: only set `skip_service_principal_aad_check` to true if you are assigning a role to a service principal.
    condition                              = optional(string, null)
    condition_version                      = optional(string, null)
    delegated_managed_identity_resource_id = optional(string, null)
    principal_type                         = optional(string, null)
  }))
  default = {}
}

variable "sku" {
  description = "The SKU name of the Azure Front Door. Default is Standard. Possible values are standard and premium.SKU name for CDN can be 'Standard_ChinaCdn' or 'Standard_Microsoft' "
  type        = string
  default     = "Standard_AzureFrontDoor"
}

variable "tags" {
  description = "Map of tags to assign to the CDN profile resource."
  type        = map(string)
  default     = null
}
