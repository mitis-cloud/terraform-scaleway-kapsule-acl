resource "scaleway_k8s_acl" "this" {
  count = var.create ? 1 : 0

  cluster_id    = var.cluster_id
  region        = var.region
  no_ip_allowed = var.no_ip_allowed ? true : null

  dynamic "acl_rules" {
    for_each = var.no_ip_allowed ? [] : var.allowed_cidrs
    content {
      ip          = acl_rules.value.ip
      description = acl_rules.value.description
    }
  }

  dynamic "acl_rules" {
    for_each = !var.no_ip_allowed && var.allow_scaleway_ranges ? [1] : []
    content {
      scaleway_ranges = true
      description     = "Scaleway-owned prefixes"
    }
  }

  lifecycle {
    precondition {
      condition     = var.no_ip_allowed || length(var.allowed_cidrs) > 0 || var.allow_scaleway_ranges
      error_message = "Refusing to apply an empty allowlist. Set no_ip_allowed = true if locking the API server down completely is genuinely intended."
    }

    precondition {
      condition     = !var.no_ip_allowed || (length(var.allowed_cidrs) == 0 && !var.allow_scaleway_ranges)
      error_message = "no_ip_allowed cannot be combined with allowed_cidrs or allow_scaleway_ranges."
    }
  }
}
