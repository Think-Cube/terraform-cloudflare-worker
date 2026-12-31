variable "account_id" {
  description = "ID of the Cloudflare account."
  type        = string
}

variable "zone_id" {
  description = "ID of the zone that serves the Worker."
  type        = string
}

variable "zone_name" {
  description = "Domain name of the zone, such as example.com."
  type        = string
}
