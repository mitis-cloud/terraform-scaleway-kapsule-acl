<a href="https://mitis.dev/en/open-source/#terraform">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.png">
    <img src="docs/assets/banner-light.png" width="100%" alt="mitis — Kapsule access rules.">
  </picture>
</a>

# terraform-scaleway-kapsule-acl

Restricts which addresses may reach a Scaleway Kapsule cluster's API server.

A Kapsule control plane always has a public IP — Scaleway does not offer a private one —
so this ACL is the only thing standing between the internet and your API server.

## Usage

```hcl
module "acl" {
  source  = "mitis-cloud/kapsule-acl/scaleway"
  version = "~> 1.0"

  cluster_id = module.cluster.id

  allowed_cidrs = [
    { ip = "203.0.113.10/32", description = "office egress" },
    { ip = module.gateway.egress_ip_cidr, description = "vpn egress" },
  ]

  allow_scaleway_ranges = true
}
```

## Read this before you apply

**Kapsule creates a `0.0.0.0/0` rule at cluster creation.** Until you apply an ACL, the
API server is open to the internet. Applying this module replaces that rule.

**Deleting the ACL silently restores `0.0.0.0/0`.** It does not fail, and it does not
warn — a `terraform destroy` reopens the API server. Guard the resource in your root
module:

```hcl
resource "terraform_data" "acl_guard" {
  input = module.acl.id
  lifecycle { prevent_destroy = true }
}
```

This module does not set `prevent_destroy` itself, because a module that cannot be
destroyed is a module nobody can clean up, and `prevent_destroy` does not accept a
variable.

**The allowlist must be IPv4.** The cluster endpoint publishes an A record and no AAAA,
so clients always connect over IPv4. On an IPv6-first workstation the address you get
from a "what is my IP" service is not the one the API server sees, and allowlisting it
locks everyone out for reasons that are not obvious from the error. The module rejects
IPv6 CIDRs at plan time.

**Keep `allow_scaleway_ranges` on** unless you have verified how your nodes reach the API
server. It ensures an allowlist containing only operator addresses cannot cut off
cluster-internal components.

**Lockout is recoverable.** ACLs are managed through the Scaleway API, not the Kubernetes
API, so a bad allowlist never locks you out of fixing it:

```bash
scw k8s acl add cluster-id=<uuid> acls.0.ip=<your-cidr>
```

## Examples

- [complete](examples/complete) — office CIDR plus Scaleway ranges.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| scaleway | >= 2.81, < 3.0 |

## Providers

| Name | Version |
|------|---------|
| scaleway | >= 2.81, < 3.0 |

## Resources

| Name | Type |
|------|------|
| [scaleway_k8s_acl.this](https://registry.terraform.io/providers/scaleway/scaleway/latest/docs/resources/k8s_acl) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster\_id | Composite ID of the cluster whose API server is being restricted. | `string` | n/a | yes |
| allow\_scaleway\_ranges | Additionally allow every Scaleway-owned prefix.<br/><br/>Keep this on unless you have verified how your nodes reach the API server: it<br/>guarantees cluster-internal components cannot be cut off by an allowlist that<br/>contains only operator addresses. | `bool` | `true` | no |
| allowed\_cidrs | CIDRs permitted to reach the Kubernetes API server.<br/><br/>These must be **IPv4**. The cluster endpoint publishes an A record only, with no<br/>AAAA, so clients always connect over IPv4 — an allowlist built from an IPv6<br/>address locks everyone out with no obvious cause. | <pre>list(object({<br/>    ip          = string<br/>    description = optional(string)<br/>  }))</pre> | `[]` | no |
| create | Whether to create any resources. | `bool` | `true` | no |
| no\_ip\_allowed | Deny every address, leaving the API server reachable by nothing. Mutually exclusive with `allowed_cidrs` and `allow_scaleway_ranges`. | `bool` | `false` | no |
| region | Scaleway region. Defaults to the provider's region when null. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| allowed\_cidrs | CIDRs permitted to reach the API server, excluding the Scaleway-ranges shorthand. |
| id | ID of the ACL resource. |
| scaleway\_ranges\_allowed | Whether Scaleway-owned prefixes are allowed in addition to the explicit CIDRs. |
<!-- END_TF_DOCS -->

## License

Apache 2.0. See [LICENSE](LICENSE).
