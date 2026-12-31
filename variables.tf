variable "account_id" {
  description = "ID of the Cloudflare account that owns the Worker."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.account_id))
    error_message = "account_id must be a 32-character Cloudflare account ID."
  }
}

variable "name" {
  description = "Name of the Worker, also its script name and its workers.dev subdomain label. Changing it creates a new Worker."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "name must be 1 to 63 lowercase letters, digits and hyphens, and must not start or end with a hyphen."
  }
}

variable "logpush" {
  description = "Send the Worker's trace events to Logpush jobs; `null` leaves it as Cloudflare sets it."
  type        = bool
  default     = null
}

variable "observability" {
  description = "Workers Logs, traces and Real-time Issues: `enabled`, `head_sampling_rate` from 0 to 1, and `logs`, `traces` and `issues` with their own settings and export `destinations`. `null` leaves them as Cloudflare sets them."
  type = object({
    enabled            = optional(bool)
    head_sampling_rate = optional(number)
    issues = optional(object({
      enabled = optional(bool)
    }))
    logs = optional(object({
      destinations       = optional(list(string))
      enabled            = optional(bool)
      head_sampling_rate = optional(number)
      invocation_logs    = optional(bool)
      persist            = optional(bool)
    }))
    traces = optional(object({
      destinations       = optional(list(string))
      enabled            = optional(bool)
      head_sampling_rate = optional(number)
      persist            = optional(bool)
      propagation_policy = optional(string)
    }))
  })
  default = null
}

variable "subdomain" {
  description = "The Worker's workers.dev URL: `enabled` serves it on `<name>.<account subdomain>.workers.dev`, `previews_enabled` serves preview URLs of versions. `null` leaves both as Cloudflare sets them."
  type = object({
    enabled          = optional(bool)
    previews_enabled = optional(bool)
  })
  default = null
}

variable "tags" {
  description = "Tags of the Worker, for filtering in the dashboard and the API."
  type        = set(string)
  default     = null
}

variable "tail_consumers" {
  description = "Other Workers, by `name`, that receive the Worker's logs as Tail Workers."
  type = set(object({
    name = string
  }))
  default = null
}

variable "previews_base_config" {
  description = "Configuration that new preview versions of the Worker start from: `env` bindings by name, `limits`, `logpush`, `observability`, `placement`, `cache_options` and `tail_consumers`. `null` leaves it as Cloudflare sets it."
  type = object({
    cache_options = optional(object({
      cross_version_cache = optional(bool)
      enabled             = optional(bool)
    }))
    env = optional(map(object({
      type = string
    })))
    limits = optional(object({
      cpu_ms      = optional(number)
      subrequests = optional(number)
    }))
    logpush = optional(bool)
    observability = optional(object({
      enabled            = optional(bool)
      head_sampling_rate = optional(number)
      issues = optional(object({
        enabled = optional(bool)
      }))
      logs = optional(object({
        destinations       = optional(list(string))
        enabled            = optional(bool)
        head_sampling_rate = optional(number)
        invocation_logs    = optional(bool)
        persist            = optional(bool)
      }))
      redact_query_string = optional(bool)
      traces = optional(object({
        destinations       = optional(list(string))
        enabled            = optional(bool)
        head_sampling_rate = optional(number)
        persist            = optional(bool)
        propagation_policy = optional(string)
      }))
    }))
    placement = optional(object({
      host     = optional(string)
      hostname = optional(string)
      mode     = optional(string)
      region   = optional(string)
      target = optional(list(object({
        host     = optional(string)
        hostname = optional(string)
        region   = optional(string)
      })))
    }))
    tail_consumers = optional(set(object({
      name = string
    })))
  })
  default = null
}

variable "force_destroy" {
  description = "Delete the Worker even while other Workers still reference it, for example through service bindings, which then fail."
  type        = bool
  default     = null
}

variable "worker_version" {
  description = <<-EOT
    Code and configuration of the Worker version to upload, with every argument of `cloudflare_worker_version`, such as:
    - `modules` with `name`, `content_type` and `content_file` or `content_base64`, and `main_module`.
    - `compatibility_date` and `compatibility_flags`.
    - `bindings`: KV, R2, D1, Durable Objects, Queues, services, secrets, variables and every other binding type. A `kv_namespace` binding without `namespace_id` binds to the namespace of `kv_namespaces` whose key equals the binding `name`.
    - `assets` for static assets, `migrations` for Durable Objects, `placement`, `limits`, `containers`, `exports` and `annotations`.
    Versions cannot change, so every change uploads a new version. `null` manages no code, for Workers whose code is deployed by Wrangler or another pipeline.
  EOT
  type = object({
    annotations = optional(object({
      workers_message = optional(string)
      workers_tag     = optional(string)
    }))
    assets = optional(object({
      config = optional(object({
        base_path          = optional(string)
        html_handling      = optional(string)
        not_found_handling = optional(string)
        run_worker_first   = optional(any)
      }))
      directory = optional(string)
      jwt       = optional(string)
    }))
    bindings = optional(list(object({
      algorithm                     = optional(string)
      allowed_destination_addresses = optional(list(string))
      allowed_sender_addresses      = optional(list(string))
      app_id                        = optional(string)
      bucket_name                   = optional(string)
      certificate_id                = optional(string)
      class_name                    = optional(string)
      database_id                   = optional(string)
      dataset                       = optional(string)
      destination_address           = optional(string)
      dispatch_namespace            = optional(string)
      entrypoint                    = optional(string)
      environment                   = optional(string)
      format                        = optional(string)
      id                            = optional(string)
      identity                      = optional(string)
      index_name                    = optional(string)
      instance_name                 = optional(string)
      json                          = optional(string)
      jurisdiction                  = optional(string)
      key_base64                    = optional(string)
      key_jwk                       = optional(string)
      name                          = string
      namespace                     = optional(string)
      namespace_id                  = optional(string)
      network_id                    = optional(string)
      old_name                      = optional(string)
      outbound = optional(object({
        params = optional(list(object({
          name = string
        })))
        worker = optional(object({
          entrypoint  = optional(string)
          environment = optional(string)
          service     = optional(string)
        }))
      }))
      part        = optional(string)
      pipeline    = optional(string)
      queue_name  = optional(string)
      script_name = optional(string)
      secret_name = optional(string)
      service     = optional(string)
      service_id  = optional(string)
      simple = optional(object({
        limit              = number
        mitigation_timeout = optional(number)
        period             = number
      }))
      store_id      = optional(string)
      stream        = optional(string)
      text          = optional(string)
      tunnel_id     = optional(string)
      type          = string
      usages        = optional(set(string))
      version_id    = optional(string)
      workflow_name = optional(string)
    })))
    cache_options = optional(object({
      cross_version_cache = optional(bool)
      enabled             = optional(bool)
    }))
    compatibility_date  = optional(string)
    compatibility_flags = optional(set(string))
    containers = optional(set(object({
      class_name = string
    })))
    exports = optional(map(object({
      cache = optional(object({
        enabled = bool
      }))
      renamed_to     = optional(string)
      state          = optional(string)
      storage        = optional(string)
      transfer_from  = optional(string)
      transferred_to = optional(string)
      type           = string
    })))
    limits = optional(object({
      cpu_ms      = optional(number)
      subrequests = optional(number)
    }))
    main_module = optional(string)
    migrations = optional(object({
      deleted_classes    = optional(list(string))
      new_classes        = optional(list(string))
      new_sqlite_classes = optional(list(string))
      new_tag            = optional(string)
      old_tag            = optional(string)
      renamed_classes = optional(list(object({
        from = optional(string)
        to   = optional(string)
      })))
      steps = optional(list(object({
        deleted_classes    = optional(list(string))
        new_classes        = optional(list(string))
        new_sqlite_classes = optional(list(string))
        renamed_classes = optional(list(object({
          from = optional(string)
          to   = optional(string)
        })))
        transferred_classes = optional(list(object({
          from        = optional(string)
          from_script = optional(string)
          to          = optional(string)
        })))
      })))
      transferred_classes = optional(list(object({
        from        = optional(string)
        from_script = optional(string)
        to          = optional(string)
      })))
    }))
    modules = optional(set(object({
      content_base64 = optional(string)
      content_file   = optional(string)
      content_type   = string
      name           = string
    })))
    package_dependencies = optional(list(object({
      installed_version    = string
      name                 = string
      package_json_version = string
    })))
    placement = optional(object({
      host     = optional(string)
      hostname = optional(string)
      mode     = optional(string)
      region   = optional(string)
      target = optional(list(object({
        host     = optional(string)
        hostname = optional(string)
        region   = optional(string)
      })))
    }))
  })
  default = null

  validation {
    condition = var.worker_version == null || alltrue([for binding in coalesce(try(var.worker_version.bindings, null), []) : contains([
      "ai", "ai_search", "ai_search_namespace", "analytics_engine", "artifacts", "assets", "browser", "d1", "data_blob",
      "dispatch_namespace", "durable_object_namespace", "flagship", "hyperdrive", "images", "inherit", "json", "k2",
      "kv_namespace", "media", "messaging", "mtls_certificate", "pipelines", "plain_text", "queue", "r2_bucket",
      "ratelimit", "secret_key", "secret_text", "secrets_store_secret", "send_email", "service", "text_blob",
      "vectorize", "version_metadata", "vpc_network", "vpc_service", "wasm_module", "workflow",
    ], binding.type)])
    error_message = "Every binding type must be one Cloudflare supports, such as kv_namespace, r2_bucket, d1, service, secret_text or plain_text."
  }

  validation {
    condition = var.worker_version == null || length([for binding in coalesce(try(var.worker_version.bindings, null), []) : binding.name]) == length(distinct([
      for binding in coalesce(try(var.worker_version.bindings, null), []) : binding.name
    ]))
    error_message = "Binding names must be unique, because each one becomes a property of env."
  }

  validation {
    condition     = var.worker_version == null || try(var.worker_version.modules, null) != null || try(var.worker_version.assets, null) != null
    error_message = "A version needs modules, assets or both."
  }
}

variable "deployment" {
  description = <<-EOT
    How the uploaded version receives traffic; `null` uploads versions without deploying them, for promotion outside Terraform.
    - `percentage`: share of traffic for the new version. Below 100, the rest goes to `previous_version_id`, for a gradual rollout.
    - `previous_version_id`: version that keeps the rest of the traffic during a gradual rollout.
    - `message`: note shown with the deployment.
    - `force`: deploy even when Cloudflare would block it, such as a rollback past a Durable Object migration.
  EOT
  type = object({
    percentage          = optional(number, 100)
    previous_version_id = optional(string)
    message             = optional(string)
    force               = optional(bool)
  })
  default = {}

  validation {
    condition     = var.deployment == null || try(var.deployment.percentage > 0 && var.deployment.percentage <= 100, false)
    error_message = "deployment.percentage must be more than 0 and at most 100."
  }

  validation {
    condition     = var.deployment == null || try(var.deployment.percentage == 100 || var.deployment.previous_version_id != null, false)
    error_message = "A deployment below 100 percent needs previous_version_id for the rest of the traffic."
  }
}

variable "routes" {
  description = "Routes on zones that run the Worker, keyed by any name that stays stable: `zone_id` and `pattern`, such as `example.com/api/*`. The zone's DNS record for the host must be proxied."
  type = map(object({
    zone_id = string
    pattern = string
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for route in values(var.routes) : can(regex("^[0-9a-f]{32}$", route.zone_id)) && trimspace(route.pattern) != ""])
    error_message = "Every route needs a 32-character zone_id and a pattern."
  }
}

variable "custom_domains" {
  description = "Hostnames served by the Worker as their origin, keyed by any name that stays stable. Cloudflare creates the DNS record and the certificate. Give `hostname`, the zone apex or a subdomain, and `zone_id` or `zone_name` when Cloudflare cannot tell the zone from the hostname."
  type = map(object({
    hostname  = string
    zone_id   = optional(string)
    zone_name = optional(string)
  }))
  default  = {}
  nullable = false
}

variable "cron_schedules" {
  description = "Cron expressions in UTC that run the Worker's `scheduled` handler, such as `*/30 * * * *`. An empty list manages no Cron Triggers."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "kv_namespaces" {
  description = "Workers KV namespaces to create for the Worker, keyed by the binding name that uses them: `title`, unique in the account, and `jurisdiction` (`eu` or `fedramp`) to keep the data in a region."
  type = map(object({
    title        = string
    jurisdiction = optional(string)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = length(distinct([for namespace in values(var.kv_namespaces) : namespace.title])) == length(var.kv_namespaces)
    error_message = "KV namespace titles must be unique."
  }

  validation {
    condition     = alltrue([for namespace in values(var.kv_namespaces) : namespace.jurisdiction == null || contains(["eu", "fedramp"], coalesce(namespace.jurisdiction, "eu"))])
    error_message = "KV namespace jurisdiction must be eu or fedramp."
  }
}
