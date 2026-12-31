output "kv_namespace_ids" {
  description = "IDs of the KV namespaces, for the kv_namespaces section of wrangler.jsonc."
  value       = module.worker.kv_namespace_ids
}
