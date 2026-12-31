terraform {
  required_version = ">= 1.14"

  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
      # 5.27.0 is the oldest release supported across the Think-Cube Cloudflare modules.
      version = ">= 5.27.0, < 6.0.0"
    }
  }
}
