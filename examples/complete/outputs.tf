output "version_id" {
  description = "ID of the new version; pass it as previous_version_id when the next version starts its rollout."
  value       = module.worker.version_id
}

output "kv_namespace_ids" {
  description = "IDs of the KV namespaces."
  value       = module.worker.kv_namespace_ids
}
