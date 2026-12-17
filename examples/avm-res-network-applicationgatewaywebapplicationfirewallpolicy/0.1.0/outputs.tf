output "http_listener_ids" {
  value       = module.avm-res-network-applicationgatewaywebapplicationfirewallpolicy.http_listener_ids
  description = "The ID of the HTTP Listener associated with the WAF Policy."
}

output "name" {
  value       = module.avm-res-network-applicationgatewaywebapplicationfirewallpolicy.name
  description = "The name of the WAF Policy."
}

output "path_based_rule_ids" {
  value       = module.avm-res-network-applicationgatewaywebapplicationfirewallpolicy.path_based_rule_ids
  description = "The ID of the Path Based Rule associated with the WAF Policy."
}

output "resource_id" {
  value       = module.avm-res-network-applicationgatewaywebapplicationfirewallpolicy.resource_id
  description = "The ID of the WAF Policy."
}
