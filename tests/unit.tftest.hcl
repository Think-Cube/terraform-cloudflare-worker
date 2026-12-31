mock_provider "cloudflare" {}

variables {
  account_id = "0123456789abcdef0123456789abcdef"
  name       = "api"
}

run "worker_only" {
  command = apply

  assert {
    condition     = cloudflare_worker.this.name == "api" && cloudflare_worker.this.account_id == var.account_id
    error_message = "The Worker must be created in the account."
  }

  assert {
    condition = (
      length(cloudflare_worker_version.this) == 0 && length(cloudflare_workers_deployment.this) == 0 &&
      length(cloudflare_workers_cron_trigger.this) == 0 && length(cloudflare_workers_route.this) == 0 &&
      length(cloudflare_workers_custom_domain.this) == 0 && length(cloudflare_workers_kv_namespace.this) == 0
    )
    error_message = "Without a version, only the Worker may be managed."
  }

  assert {
    condition     = output.version_id == null && output.deployment_id == null
    error_message = "Version and deployment outputs must be null without a version."
  }
}

run "version_with_bindings" {
  command = apply

  variables {
    observability = {
      enabled = true
      logs    = { enabled = true, invocation_logs = true }
    }
    subdomain = { enabled = false }
    kv_namespaces = {
      CACHE = { title = "api-cache" }
    }
    worker_version = {
      main_module        = "index.js"
      compatibility_date = "2026-12-01"
      modules = [{
        name           = "index.js"
        content_type   = "application/javascript+module"
        content_base64 = "ZXhwb3J0IGRlZmF1bHQgeyBmZXRjaCgpIHsgcmV0dXJuIG5ldyBSZXNwb25zZSgib2siKSB9IH0="
      }]
      bindings = [
        { name = "CACHE", type = "kv_namespace" },
        { name = "SESSIONS", type = "kv_namespace", namespace_id = "fedcba9876543210fedcba9876543210" },
        { name = "ENVIRONMENT", type = "plain_text", text = "production" },
        { name = "API_KEY", type = "secret_text", text = "not-a-real-secret" },
      ]
    }
  }

  assert {
    condition     = cloudflare_worker_version.this[0].worker_id == cloudflare_worker.this.id
    error_message = "The version must belong to the Worker."
  }

  assert {
    condition     = cloudflare_worker_version.this[0].bindings[0].namespace_id == cloudflare_workers_kv_namespace.this["CACHE"].id
    error_message = "A kv_namespace binding without namespace_id must bind to the namespace of the same key."
  }

  assert {
    condition     = cloudflare_worker_version.this[0].bindings[1].namespace_id == "fedcba9876543210fedcba9876543210"
    error_message = "An explicit namespace_id must be kept."
  }

  assert {
    condition = (
      length(cloudflare_workers_deployment.this) == 1 &&
      length(cloudflare_workers_deployment.this[0].versions) == 1 &&
      cloudflare_workers_deployment.this[0].versions[0].percentage == 100 &&
      cloudflare_workers_deployment.this[0].versions[0].version_id == cloudflare_worker_version.this[0].id
    )
    error_message = "The new version must get all traffic by default."
  }

  assert {
    condition     = output.version_id == cloudflare_worker_version.this[0].id && output.kv_namespace_ids["CACHE"] != null
    error_message = "Outputs must expose the version and the KV namespaces."
  }
}

run "gradual_rollout" {
  command = apply

  variables {
    worker_version = {
      main_module = "index.js"
      modules     = [{ name = "index.js", content_type = "application/javascript+module", content_base64 = "e30=" }]
    }
    deployment = {
      percentage          = 10
      previous_version_id = "11111111-2222-3333-4444-555555555555"
      message             = "Canary"
    }
  }

  assert {
    condition = (
      cloudflare_workers_deployment.this[0].versions[0].percentage == 10 &&
      cloudflare_workers_deployment.this[0].versions[1].version_id == "11111111-2222-3333-4444-555555555555" &&
      cloudflare_workers_deployment.this[0].versions[1].percentage == 90
    )
    error_message = "A gradual rollout must split traffic between the new and the previous version."
  }

  assert {
    condition     = cloudflare_workers_deployment.this[0].annotations.workers_message == "Canary"
    error_message = "The deployment message must be passed through."
  }
}

run "upload_without_deploying" {
  command = apply

  variables {
    worker_version = {
      main_module = "index.js"
      modules     = [{ name = "index.js", content_type = "application/javascript+module", content_base64 = "e30=" }]
    }
    deployment = null
  }

  assert {
    condition     = length(cloudflare_worker_version.this) == 1 && length(cloudflare_workers_deployment.this) == 0
    error_message = "With deployment = null, the version must be uploaded but not deployed."
  }
}

run "triggers" {
  command = apply

  variables {
    cron_schedules = ["*/30 * * * *", "0 3 * * 1"]
    routes = {
      api = { zone_id = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", pattern = "example.com/api/*" }
    }
    custom_domains = {
      app = { hostname = "app.example.com", zone_id = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" }
    }
  }

  assert {
    condition     = length(cloudflare_workers_cron_trigger.this[0].schedules) == 2 && cloudflare_workers_cron_trigger.this[0].schedules[1].cron == "0 3 * * 1"
    error_message = "Every cron schedule must be managed."
  }

  assert {
    condition     = cloudflare_workers_route.this["api"].script == "api" && cloudflare_workers_route.this["api"].pattern == "example.com/api/*"
    error_message = "Routes must run the Worker."
  }

  assert {
    condition     = cloudflare_workers_custom_domain.this["app"].service == "api" && cloudflare_workers_custom_domain.this["app"].hostname == "app.example.com"
    error_message = "Custom domains must be served by the Worker."
  }
}

run "invalid_name" {
  command = plan

  variables {
    name = "My_Worker"
  }

  expect_failures = [var.name]
}

run "invalid_account_id" {
  command = plan

  variables {
    account_id = "not-an-account"
  }

  expect_failures = [var.account_id]
}

run "invalid_binding_type" {
  command = plan

  variables {
    worker_version = {
      modules  = [{ name = "index.js", content_type = "application/javascript+module", content_base64 = "e30=" }]
      bindings = [{ name = "DB", type = "postgres" }]
    }
  }

  expect_failures = [var.worker_version]
}

run "duplicate_binding_names" {
  command = plan

  variables {
    worker_version = {
      modules = [{ name = "index.js", content_type = "application/javascript+module", content_base64 = "e30=" }]
      bindings = [
        { name = "VALUE", type = "plain_text", text = "a" },
        { name = "VALUE", type = "plain_text", text = "b" },
      ]
    }
  }

  expect_failures = [var.worker_version]
}

run "version_without_code" {
  command = plan

  variables {
    worker_version = {
      compatibility_date = "2026-12-01"
    }
  }

  expect_failures = [var.worker_version]
}

run "zero_percentage" {
  command = plan

  variables {
    deployment = { percentage = 0 }
  }

  expect_failures = [var.deployment]
}

run "partial_rollout_without_previous" {
  command = plan

  variables {
    deployment = { percentage = 50 }
  }

  expect_failures = [var.deployment]
}

run "invalid_route_zone" {
  command = plan

  variables {
    routes = {
      bad = { zone_id = "example.com", pattern = "example.com/*" }
    }
  }

  expect_failures = [var.routes]
}

run "duplicate_kv_titles" {
  command = plan

  variables {
    kv_namespaces = {
      ONE = { title = "same" }
      TWO = { title = "same" }
    }
  }

  expect_failures = [var.kv_namespaces]
}

run "invalid_kv_jurisdiction" {
  command = plan

  variables {
    kv_namespaces = {
      DATA = { title = "data", jurisdiction = "us" }
    }
  }

  expect_failures = [var.kv_namespaces]
}
