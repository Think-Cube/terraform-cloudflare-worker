# terraform-cloudflare-worker

[![CI](https://github.com/Think-Cube/terraform-cloudflare-worker/actions/workflows/module.yml/badge.svg)](https://github.com/Think-Cube/terraform-cloudflare-worker/actions/workflows/module.yml)
[![Release](https://img.shields.io/github/v/release/Think-Cube/terraform-cloudflare-worker)](https://github.com/Think-Cube/terraform-cloudflare-worker/releases)
[![License](https://img.shields.io/github/license/Think-Cube/terraform-cloudflare-worker)](LICENSE)

Terraform module for a Cloudflare Worker: the Worker and its settings, versions of its code with every binding type, deployments including gradual rollouts, routes, custom domains, Cron Triggers and the KV namespaces it uses.

It is built on the provider's `cloudflare_worker`, `cloudflare_worker_version` and `cloudflare_workers_deployment` resources, which separate the Worker from its immutable versions, as Wrangler and the dashboard do.

## Usage

```hcl
module "worker" {
  source = "git::https://github.com/Think-Cube/terraform-cloudflare-worker.git?ref=v1.0.0"

  account_id = "0123456789abcdef0123456789abcdef"
  name       = "hello"

  worker_version = {
    main_module        = "index.js"
    compatibility_date = "2026-12-01"
    modules = [{
      name         = "index.js"
      content_type = "application/javascript+module"
      content_file = "${path.module}/src/index.js"
    }]
  }

  custom_domains = {
    hello = { hostname = "hello.example.com" }
  }
}
```

Pin `ref` to a release tag. Dependabot's `terraform` ecosystem proposes new releases of modules sourced this way.

The module does not configure the `cloudflare` provider; configure it in your root module, for example with an API token in `CLOUDFLARE_API_TOKEN`. The token needs `Workers Scripts:Edit` and, for what you use, `Workers KV Storage:Edit` on the account and `Workers Routes:Edit` on the zones.

`content_file` points to the built bundle: build it before `terraform plan`, for example with `wrangler deploy --dry-run --outdir dist` or esbuild. The provider uploads the file when its content changes.

### Versions and deployments

A version is immutable code and configuration, and a deployment decides which versions get traffic. Every change to `worker_version` uploads a new version, and `deployment` moves traffic to it:

- By default the new version gets all traffic.
- For a gradual rollout, set `deployment.percentage` below 100 and `previous_version_id` to the version that is live now, from the `version_id` output. Raise the percentage in later applies until it reaches 100.
- With `deployment = null`, versions are uploaded but not deployed, for promotion in the dashboard or with Wrangler.

### Code deployed by Wrangler

With `worker_version = null`, the module manages the Worker, its KV namespaces, routes, custom domains and Cron Triggers, and the application's pipeline deploys the code with `wrangler deploy`, as in the [wrangler-deploys-code](examples/wrangler-deploys-code) example. Keep the settings that Terraform manages, such as observability, out of `wrangler.jsonc`, so that the two do not overwrite each other.

### Bindings

`worker_version.bindings` accepts every binding type of the provider: KV, R2, D1, Durable Objects, Queues, Hyperdrive, Vectorize, Workers AI, services, Workflows, Secrets Store, rate limits, variables, secrets and more. A `kv_namespace` binding without `namespace_id` binds to the namespace of `kv_namespaces` whose key equals the binding name, so a Worker and its storage need one apply.

Pass secret values to `secret_text` bindings from sensitive variables or a secrets manager, never from files in the repository. They are stored in the Terraform state, so keep the state encrypted and access-controlled.

### Plans

Workers run on every plan. A Free account has lower limits, such as CPU time, the number of Cron Triggers and the size of the code, and some settings, such as `limits.cpu_ms` above the Free limit, need Workers Paid. Cloudflare rejects what the plan does not allow at apply, with its own error.

### Not covered

- `cloudflare_workers_script`, the older resource that manages the same Worker in one piece. Do not manage one Worker with both.
- `cloudflare_workers_script_subdomain`, which `subdomain` replaces.
- KV entries, which are application data rather than infrastructure.
- Workers for Platforms dispatch namespaces, which hold many Workers and belong in their own configuration.
- Arguments that provider 5.30 added, such as `observability.agents`, `exports.container`, deployment `code_update_strategy` and KV namespace `mode`, because the module supports provider 5.27. They come with the release that raises the minimum provider version.

More in [examples](examples):

- [basic](examples/basic): a Worker with its code from a file on its own hostname.
- [complete](examples/complete): KV, a variable and a secret, Workers Logs, Smart Placement, a route, a Cron Trigger and a gradual rollout.
- [wrangler-deploys-code](examples/wrangler-deploys-code): Terraform for the Worker's infrastructure, Wrangler for its code.

## Development

The module is tested with `terraform test` against a mocked `cloudflare` provider, so no Cloudflare account is needed:

```bash
terraform fmt -recursive
terraform init -backend=false
terraform test
terraform-docs .
```

Pull requests also run TFLint, a Trivy misconfiguration scan and the tests on the oldest and newest supported Terraform and provider versions.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.14 |
| cloudflare | >= 5.27.0, < 6.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| cloudflare | >= 5.27.0, < 6.0.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [cloudflare_worker.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/worker) | resource |
| [cloudflare_worker_version.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/worker_version) | resource |
| [cloudflare_workers_cron_trigger.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/workers_cron_trigger) | resource |
| [cloudflare_workers_custom_domain.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/workers_custom_domain) | resource |
| [cloudflare_workers_deployment.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/workers_deployment) | resource |
| [cloudflare_workers_kv_namespace.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/workers_kv_namespace) | resource |
| [cloudflare_workers_route.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/workers_route) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| account_id | ID of the Cloudflare account that owns the Worker. | `string` | n/a | yes |
| name | Name of the Worker, also its script name and its workers.dev subdomain label. Changing it creates a new Worker. | `string` | n/a | yes |
| cron_schedules | Cron expressions in UTC that run the Worker's `scheduled` handler, such as `*/30 * * * *`. An empty list manages no Cron Triggers. | `list(string)` | `[]` | no |
| custom_domains | Hostnames served by the Worker as their origin, keyed by any name that stays stable. Cloudflare creates the DNS record and the certificate. Give `hostname`, the zone apex or a subdomain, and `zone_id` or `zone_name` when Cloudflare cannot tell the zone from the hostname. | <pre>map(object({<br/>    hostname  = string<br/>    zone_id   = optional(string)<br/>    zone_name = optional(string)<br/>  }))</pre> | `{}` | no |
| deployment | How the uploaded version receives traffic; `null` uploads versions without deploying them, for promotion outside Terraform.<br/>- `percentage`: share of traffic for the new version. Below 100, the rest goes to `previous_version_id`, for a gradual rollout.<br/>- `previous_version_id`: version that keeps the rest of the traffic during a gradual rollout.<br/>- `message`: note shown with the deployment.<br/>- `force`: deploy even when Cloudflare would block it, such as a rollback past a Durable Object migration. | <pre>object({<br/>    percentage          = optional(number, 100)<br/>    previous_version_id = optional(string)<br/>    message             = optional(string)<br/>    force               = optional(bool)<br/>  })</pre> | `{}` | no |
| force_destroy | Delete the Worker even while other Workers still reference it, for example through service bindings, which then fail. | `bool` | `null` | no |
| kv_namespaces | Workers KV namespaces to create for the Worker, keyed by the binding name that uses them: `title`, unique in the account, and `jurisdiction` (`eu` or `fedramp`) to keep the data in a region. | <pre>map(object({<br/>    title        = string<br/>    jurisdiction = optional(string)<br/>  }))</pre> | `{}` | no |
| logpush | Send the Worker's trace events to Logpush jobs; `null` leaves it as Cloudflare sets it. | `bool` | `null` | no |
| observability | Workers Logs, traces and Real-time Issues: `enabled`, `head_sampling_rate` from 0 to 1, and `logs`, `traces` and `issues` with their own settings and export `destinations`. `null` leaves them as Cloudflare sets them. | <pre>object({<br/>    enabled            = optional(bool)<br/>    head_sampling_rate = optional(number)<br/>    issues = optional(object({<br/>      enabled = optional(bool)<br/>    }))<br/>    logs = optional(object({<br/>      destinations       = optional(list(string))<br/>      enabled            = optional(bool)<br/>      head_sampling_rate = optional(number)<br/>      invocation_logs    = optional(bool)<br/>      persist            = optional(bool)<br/>    }))<br/>    traces = optional(object({<br/>      destinations       = optional(list(string))<br/>      enabled            = optional(bool)<br/>      head_sampling_rate = optional(number)<br/>      persist            = optional(bool)<br/>      propagation_policy = optional(string)<br/>    }))<br/>  })</pre> | `null` | no |
| previews_base_config | Configuration that new preview versions of the Worker start from: `env` bindings by name, `limits`, `logpush`, `observability`, `placement`, `cache_options` and `tail_consumers`. `null` leaves it as Cloudflare sets it. | <pre>object({<br/>    cache_options = optional(object({<br/>      cross_version_cache = optional(bool)<br/>      enabled             = optional(bool)<br/>    }))<br/>    env = optional(map(object({<br/>      type = string<br/>    })))<br/>    limits = optional(object({<br/>      cpu_ms      = optional(number)<br/>      subrequests = optional(number)<br/>    }))<br/>    logpush = optional(bool)<br/>    observability = optional(object({<br/>      enabled            = optional(bool)<br/>      head_sampling_rate = optional(number)<br/>      issues = optional(object({<br/>        enabled = optional(bool)<br/>      }))<br/>      logs = optional(object({<br/>        destinations       = optional(list(string))<br/>        enabled            = optional(bool)<br/>        head_sampling_rate = optional(number)<br/>        invocation_logs    = optional(bool)<br/>        persist            = optional(bool)<br/>      }))<br/>      redact_query_string = optional(bool)<br/>      traces = optional(object({<br/>        destinations       = optional(list(string))<br/>        enabled            = optional(bool)<br/>        head_sampling_rate = optional(number)<br/>        persist            = optional(bool)<br/>        propagation_policy = optional(string)<br/>      }))<br/>    }))<br/>    placement = optional(object({<br/>      host     = optional(string)<br/>      hostname = optional(string)<br/>      mode     = optional(string)<br/>      region   = optional(string)<br/>      target = optional(list(object({<br/>        host     = optional(string)<br/>        hostname = optional(string)<br/>        region   = optional(string)<br/>      })))<br/>    }))<br/>    tail_consumers = optional(set(object({<br/>      name = string<br/>    })))<br/>  })</pre> | `null` | no |
| routes | Routes on zones that run the Worker, keyed by any name that stays stable: `zone_id` and `pattern`, such as `example.com/api/*`. The zone's DNS record for the host must be proxied. | <pre>map(object({<br/>    zone_id = string<br/>    pattern = string<br/>  }))</pre> | `{}` | no |
| subdomain | The Worker's workers.dev URL: `enabled` serves it on `<name>.<account subdomain>.workers.dev`, `previews_enabled` serves preview URLs of versions. `null` leaves both as Cloudflare sets them. | <pre>object({<br/>    enabled          = optional(bool)<br/>    previews_enabled = optional(bool)<br/>  })</pre> | `null` | no |
| tags | Tags of the Worker, for filtering in the dashboard and the API. | `set(string)` | `null` | no |
| tail_consumers | Other Workers, by `name`, that receive the Worker's logs as Tail Workers. | <pre>set(object({<br/>    name = string<br/>  }))</pre> | `null` | no |
| worker_version | Code and configuration of the Worker version to upload, with every argument of `cloudflare_worker_version`, such as:<br/>- `modules` with `name`, `content_type` and `content_file` or `content_base64`, and `main_module`.<br/>- `compatibility_date` and `compatibility_flags`.<br/>- `bindings`: KV, R2, D1, Durable Objects, Queues, services, secrets, variables and every other binding type. A `kv_namespace` binding without `namespace_id` binds to the namespace of `kv_namespaces` whose key equals the binding `name`.<br/>- `assets` for static assets, `migrations` for Durable Objects, `placement`, `limits`, `containers`, `exports` and `annotations`.<br/>Versions cannot change, so every change uploads a new version. `null` manages no code, for Workers whose code is deployed by Wrangler or another pipeline. | <pre>object({<br/>    annotations = optional(object({<br/>      workers_message = optional(string)<br/>      workers_tag     = optional(string)<br/>    }))<br/>    assets = optional(object({<br/>      config = optional(object({<br/>        base_path          = optional(string)<br/>        html_handling      = optional(string)<br/>        not_found_handling = optional(string)<br/>        run_worker_first   = optional(any)<br/>      }))<br/>      directory = optional(string)<br/>      jwt       = optional(string)<br/>    }))<br/>    bindings = optional(list(object({<br/>      algorithm                     = optional(string)<br/>      allowed_destination_addresses = optional(list(string))<br/>      allowed_sender_addresses      = optional(list(string))<br/>      app_id                        = optional(string)<br/>      bucket_name                   = optional(string)<br/>      certificate_id                = optional(string)<br/>      class_name                    = optional(string)<br/>      database_id                   = optional(string)<br/>      dataset                       = optional(string)<br/>      destination_address           = optional(string)<br/>      dispatch_namespace            = optional(string)<br/>      entrypoint                    = optional(string)<br/>      environment                   = optional(string)<br/>      format                        = optional(string)<br/>      id                            = optional(string)<br/>      identity                      = optional(string)<br/>      index_name                    = optional(string)<br/>      instance_name                 = optional(string)<br/>      json                          = optional(string)<br/>      jurisdiction                  = optional(string)<br/>      key_base64                    = optional(string)<br/>      key_jwk                       = optional(string)<br/>      name                          = string<br/>      namespace                     = optional(string)<br/>      namespace_id                  = optional(string)<br/>      network_id                    = optional(string)<br/>      old_name                      = optional(string)<br/>      outbound = optional(object({<br/>        params = optional(list(object({<br/>          name = string<br/>        })))<br/>        worker = optional(object({<br/>          entrypoint  = optional(string)<br/>          environment = optional(string)<br/>          service     = optional(string)<br/>        }))<br/>      }))<br/>      part        = optional(string)<br/>      pipeline    = optional(string)<br/>      queue_name  = optional(string)<br/>      script_name = optional(string)<br/>      secret_name = optional(string)<br/>      service     = optional(string)<br/>      service_id  = optional(string)<br/>      simple = optional(object({<br/>        limit              = number<br/>        mitigation_timeout = optional(number)<br/>        period             = number<br/>      }))<br/>      store_id      = optional(string)<br/>      stream        = optional(string)<br/>      text          = optional(string)<br/>      tunnel_id     = optional(string)<br/>      type          = string<br/>      usages        = optional(set(string))<br/>      version_id    = optional(string)<br/>      workflow_name = optional(string)<br/>    })))<br/>    cache_options = optional(object({<br/>      cross_version_cache = optional(bool)<br/>      enabled             = optional(bool)<br/>    }))<br/>    compatibility_date  = optional(string)<br/>    compatibility_flags = optional(set(string))<br/>    containers = optional(set(object({<br/>      class_name = string<br/>    })))<br/>    exports = optional(map(object({<br/>      cache = optional(object({<br/>        enabled = bool<br/>      }))<br/>      renamed_to     = optional(string)<br/>      state          = optional(string)<br/>      storage        = optional(string)<br/>      transfer_from  = optional(string)<br/>      transferred_to = optional(string)<br/>      type           = string<br/>    })))<br/>    limits = optional(object({<br/>      cpu_ms      = optional(number)<br/>      subrequests = optional(number)<br/>    }))<br/>    main_module = optional(string)<br/>    migrations = optional(object({<br/>      deleted_classes    = optional(list(string))<br/>      new_classes        = optional(list(string))<br/>      new_sqlite_classes = optional(list(string))<br/>      new_tag            = optional(string)<br/>      old_tag            = optional(string)<br/>      renamed_classes = optional(list(object({<br/>        from = optional(string)<br/>        to   = optional(string)<br/>      })))<br/>      steps = optional(list(object({<br/>        deleted_classes    = optional(list(string))<br/>        new_classes        = optional(list(string))<br/>        new_sqlite_classes = optional(list(string))<br/>        renamed_classes = optional(list(object({<br/>          from = optional(string)<br/>          to   = optional(string)<br/>        })))<br/>        transferred_classes = optional(list(object({<br/>          from        = optional(string)<br/>          from_script = optional(string)<br/>          to          = optional(string)<br/>        })))<br/>      })))<br/>      transferred_classes = optional(list(object({<br/>        from        = optional(string)<br/>        from_script = optional(string)<br/>        to          = optional(string)<br/>      })))<br/>    }))<br/>    modules = optional(set(object({<br/>      content_base64 = optional(string)<br/>      content_file   = optional(string)<br/>      content_type   = string<br/>      name           = string<br/>    })))<br/>    package_dependencies = optional(list(object({<br/>      installed_version    = string<br/>      name                 = string<br/>      package_json_version = string<br/>    })))<br/>    placement = optional(object({<br/>      host     = optional(string)<br/>      hostname = optional(string)<br/>      mode     = optional(string)<br/>      region   = optional(string)<br/>      target = optional(list(object({<br/>        host     = optional(string)<br/>        hostname = optional(string)<br/>        region   = optional(string)<br/>      })))<br/>    }))<br/>  })</pre> | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| custom_domain_ids | IDs of the custom domains, by the keys of `custom_domains`. |
| deployment_id | ID of the deployment, or `null` when the module does not deploy. |
| id | ID of the Worker. |
| kv_namespace_ids | IDs of the KV namespaces, by the keys of `kv_namespaces`. |
| name | Name of the Worker, for service bindings, routes and Tail Workers elsewhere. |
| resource | The whole `cloudflare_worker` resource, for attributes without a dedicated output. The version is left out because its bindings can hold secrets. |
| route_ids | IDs of the routes, by the keys of `routes`. |
| version_id | ID of the uploaded version, or `null` when the module manages no code. Pass it as `previous_version_id` to start a gradual rollout of the next version. |
<!-- END_TF_DOCS -->

## License

This project is licensed under the [MIT License](LICENSE).
