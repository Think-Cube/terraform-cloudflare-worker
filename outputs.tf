output "id" {
  description = "ID of the Worker."
  value       = cloudflare_worker.this.id
}

output "name" {
  description = "Name of the Worker, for service bindings, routes and Tail Workers elsewhere."
  value       = cloudflare_worker.this.name
}

output "version_id" {
  description = "ID of the uploaded version, or `null` when the module manages no code. Pass it as `previous_version_id` to start a gradual rollout of the next version."
  value       = one(cloudflare_worker_version.this[*].id)
}

output "deployment_id" {
  description = "ID of the deployment, or `null` when the module does not deploy."
  value       = one(cloudflare_workers_deployment.this[*].id)
}

output "kv_namespace_ids" {
  description = "IDs of the KV namespaces, by the keys of `kv_namespaces`."
  value       = { for key, namespace in cloudflare_workers_kv_namespace.this : key => namespace.id }
}

output "route_ids" {
  description = "IDs of the routes, by the keys of `routes`."
  value       = { for key, route in cloudflare_workers_route.this : key => route.id }
}

output "custom_domain_ids" {
  description = "IDs of the custom domains, by the keys of `custom_domains`."
  value       = { for key, domain in cloudflare_workers_custom_domain.this : key => domain.id }
}

output "resource" {
  description = "The whole `cloudflare_worker` resource, for attributes without a dedicated output. The version is left out because its bindings can hold secrets."
  value       = cloudflare_worker.this
}
