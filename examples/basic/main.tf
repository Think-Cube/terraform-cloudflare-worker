# A Worker with its code from a file, served on its own hostname.
module "worker" {
  # Outside this repository:
  # source = "git::https://github.com/Think-Cube/terraform-cloudflare-worker.git?ref=v1.0.0"
  source = "../.."

  account_id = var.account_id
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
    hello = {
      hostname = "hello.${var.zone_name}"
      zone_id  = var.zone_id
    }
  }
}
