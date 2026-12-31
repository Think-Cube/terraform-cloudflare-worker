locals {
  # kv_namespace bindings without a namespace_id bind to the namespace created under the same key.
  bindings = try(var.worker_version.bindings, null) == null ? null : [
    for binding in var.worker_version.bindings : merge(binding, {
      namespace_id = (
        binding.type == "kv_namespace" && binding.namespace_id == null && contains(keys(var.kv_namespaces), binding.name)
        ? cloudflare_workers_kv_namespace.this[binding.name].id
        : binding.namespace_id
      )
    })
  ]
}

resource "cloudflare_worker" "this" {
  account_id           = var.account_id
  name                 = var.name
  logpush              = var.logpush
  observability        = var.observability
  subdomain            = var.subdomain
  tags                 = var.tags
  tail_consumers       = var.tail_consumers
  previews_base_config = var.previews_base_config
  force                = var.force_destroy
}

resource "cloudflare_workers_kv_namespace" "this" {
  for_each = var.kv_namespaces

  account_id   = var.account_id
  title        = each.value.title
  jurisdiction = each.value.jurisdiction
}

resource "cloudflare_worker_version" "this" {
  count = var.worker_version != null ? 1 : 0

  account_id           = var.account_id
  worker_id            = cloudflare_worker.this.id
  annotations          = var.worker_version.annotations
  assets               = var.worker_version.assets
  bindings             = local.bindings
  cache_options        = var.worker_version.cache_options
  compatibility_date   = var.worker_version.compatibility_date
  compatibility_flags  = var.worker_version.compatibility_flags
  containers           = var.worker_version.containers
  exports              = var.worker_version.exports
  limits               = var.worker_version.limits
  main_module          = var.worker_version.main_module
  migrations           = var.worker_version.migrations
  modules              = var.worker_version.modules
  package_dependencies = var.worker_version.package_dependencies
  placement            = var.worker_version.placement

  # Versions are immutable: the new one must exist before the deployment moves to it.
  lifecycle {
    create_before_destroy = true
  }
}

resource "cloudflare_workers_deployment" "this" {
  count = var.worker_version != null && var.deployment != null ? 1 : 0

  account_id  = var.account_id
  script_name = cloudflare_worker.this.name
  strategy    = "percentage"
  force       = var.deployment.force
  annotations = var.deployment.message == null ? null : { workers_message = var.deployment.message }
  versions = concat(
    [{ version_id = cloudflare_worker_version.this[0].id, percentage = var.deployment.percentage }],
    var.deployment.percentage < 100 ? [{ version_id = var.deployment.previous_version_id, percentage = 100 - var.deployment.percentage }] : [],
  )
}

resource "cloudflare_workers_cron_trigger" "this" {
  count = length(var.cron_schedules) > 0 ? 1 : 0

  account_id  = var.account_id
  script_name = cloudflare_worker.this.name
  schedules   = [for cron in var.cron_schedules : { cron = cron }]

  depends_on = [cloudflare_workers_deployment.this]
}

resource "cloudflare_workers_route" "this" {
  for_each = var.routes

  zone_id = each.value.zone_id
  pattern = each.value.pattern
  script  = cloudflare_worker.this.name

  depends_on = [cloudflare_workers_deployment.this]
}

resource "cloudflare_workers_custom_domain" "this" {
  for_each = var.custom_domains

  account_id = var.account_id
  hostname   = each.value.hostname
  zone_id    = each.value.zone_id
  zone_name  = each.value.zone_name
  service    = cloudflare_worker.this.name

  depends_on = [cloudflare_workers_deployment.this]
}
