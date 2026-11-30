output "model_references" {
  value       = module.avm-res-cognitiveservices-account.model_references
  description = "Agent model references keyed by gateway deployment name. Selection is explicit; existence does not establish inference readiness."
}

output "name" {
  value       = module.avm-res-cognitiveservices-account.name
  description = "Name of the project-scoped connection."
}

output "resource_id" {
  value       = module.avm-res-cognitiveservices-account.resource_id
  description = "ARM resource ID of the project-scoped connection."
}
