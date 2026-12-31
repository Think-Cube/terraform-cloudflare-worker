variable "account_id" {
  description = "ID of the Cloudflare account."
  type        = string
}

variable "zone_id" {
  description = "ID of the zone with the route."
  type        = string
}

variable "zone_name" {
  description = "Domain name of the zone, such as example.com."
  type        = string
}

variable "upstream_token" {
  description = "Token the Worker sends upstream; pass it with TF_VAR_upstream_token, never in a file."
  type        = string
  sensitive   = true
}

variable "canary_percentage" {
  description = "Share of traffic for the new version."
  type        = number
  default     = 100
}

variable "previous_version_id" {
  description = "Version that keeps the rest of the traffic while canary_percentage is below 100."
  type        = string
  default     = null
}
