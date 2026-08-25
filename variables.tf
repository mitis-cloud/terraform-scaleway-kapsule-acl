variable "create" {
  type        = bool
  description = "Whether to create any resources."
  default     = true
}

variable "cluster_id" {
  type        = string
  description = "Composite ID of the cluster whose API server is being restricted."
}

variable "region" {
  type        = string
  description = "Scaleway region. Defaults to the provider's region when null."
  default     = null
}

variable "allowed_cidrs" {
  type = list(object({
    ip          = string
    description = optional(string)
  }))
  description = <<-EOT
    CIDRs permitted to reach the Kubernetes API server.

    These must be **IPv4**. The cluster endpoint publishes an A record only, with no
    AAAA, so clients always connect over IPv4 — an allowlist built from an IPv6
    address locks everyone out with no obvious cause.
  EOT
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_cidrs : can(cidrhost(c.ip, 0)) && !strcontains(c.ip, ":")])
    error_message = "Each allowed CIDR must be a valid IPv4 CIDR. The API server endpoint has no AAAA record, so IPv6 entries would never match."
  }
}

variable "allow_scaleway_ranges" {
  type        = bool
  description = <<-EOT
    Additionally allow every Scaleway-owned prefix.

    Keep this on unless you have verified how your nodes reach the API server: it
    guarantees cluster-internal components cannot be cut off by an allowlist that
    contains only operator addresses.
  EOT
  default     = true
}

variable "no_ip_allowed" {
  type        = bool
  description = "Deny every address, leaving the API server reachable by nothing. Mutually exclusive with `allowed_cidrs` and `allow_scaleway_ranges`."
  default     = false
}
