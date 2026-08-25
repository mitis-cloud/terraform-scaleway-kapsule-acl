output "id" {
  description = "ID of the ACL resource."
  value       = one(scaleway_k8s_acl.this[*].id)
}

output "allowed_cidrs" {
  description = "CIDRs permitted to reach the API server, excluding the Scaleway-ranges shorthand."
  value       = var.no_ip_allowed ? [] : [for c in var.allowed_cidrs : c.ip]
}

output "scaleway_ranges_allowed" {
  description = "Whether Scaleway-owned prefixes are allowed in addition to the explicit CIDRs."
  value       = !var.no_ip_allowed && var.allow_scaleway_ranges
}
