# Terraform owns the Worker's settings, storage and routing; the application's pipeline deploys the code
# with `wrangler deploy`, so the module manages no version.
module "worker" {
  # Outside this repository:
  # source = "git::https://github.com/Think-Cube/terraform-cloudflare-worker.git?ref=v1.0.0"
  source = "../.."

  account_id = var.account_id
  name       = "shop-frontend"

  observability = {
    enabled = true
  }

  kv_namespaces = {
    SESSIONS = { title = "shop-sessions", jurisdiction = "eu" }
  }

  routes = {
    shop = {
      zone_id = var.zone_id
      pattern = "shop.${var.zone_name}/*"
    }
  }
}
