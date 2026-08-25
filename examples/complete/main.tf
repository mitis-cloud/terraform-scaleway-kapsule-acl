terraform {
  required_version = ">= 1.5.0"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.81, < 3.0"
    }
  }
}

provider "scaleway" {
  region = "fr-par"
}

variable "cluster_id" {
  type        = string
  description = "Composite ID of an existing Kapsule cluster."
}

variable "office_cidr" {
  type        = string
  description = "IPv4 CIDR your operators connect from."
  default     = "203.0.113.10/32"
}

module "acl" {
  source = "../../"

  cluster_id = var.cluster_id

  allowed_cidrs = [
    {
      ip          = var.office_cidr
      description = "office egress"
    },
  ]

  allow_scaleway_ranges = true
}
