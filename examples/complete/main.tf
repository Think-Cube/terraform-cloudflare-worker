# An API Worker with a KV cache, a variable and a secret, Workers Logs, a route and a Cron Trigger,
# rolled out gradually: set previous_version_id to the version now live and raise canary_percentage to 100 in steps.
module "worker" {
  # Outside this repository:
  # source = "git::https://github.com/Think-Cube/terraform-cloudflare-worker.git?ref=v1.0.0"
  source = "../.."

  account_id = var.account_id
  name       = "api"
  tags       = ["team:platform", "env:production"]

  observability = {
    enabled            = true
    head_sampling_rate = 1
    logs = {
      enabled         = true
      invocation_logs = true
    }
  }

  subdomain = {
    enabled          = false
    previews_enabled = false
  }

  kv_namespaces = {
    CACHE = { title = "api-cache" }
  }

  worker_version = {
    main_module         = "index.js"
    compatibility_date  = "2026-12-01"
    compatibility_flags = ["nodejs_compat"]
    modules = [{
      name         = "index.js"
      content_type = "application/javascript+module"
      content_file = "${path.module}/src/index.js"
    }]
    bindings = [
      # Bound to the namespace of kv_namespaces with the same key.
      { name = "CACHE", type = "kv_namespace" },
      { name = "ENVIRONMENT", type = "plain_text", text = "production" },
      { name = "UPSTREAM_TOKEN", type = "secret_text", text = var.upstream_token },
    ]
    placement = {
      mode = "smart"
    }
    limits = {
      cpu_ms = 50
    }
    annotations = {
      workers_message = "Deployed by Terraform"
    }
  }

  deployment = {
    percentage          = var.canary_percentage
    previous_version_id = var.previous_version_id
    message             = "Rollout at ${var.canary_percentage}%"
  }

  routes = {
    api = {
      zone_id = var.zone_id
      pattern = "${var.zone_name}/api/*"
    }
  }

  cron_schedules = ["*/30 * * * *"]
}
