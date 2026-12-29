resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

locals {
  unique = "${var.name}${random_string.suffix.result}"
}

# The same module builds both regions, so they cannot drift apart.
module "primary" {
  source = "./modules/regional-stack"

  name           = var.name
  role           = "primary"
  location       = var.primary_location
  address_space  = "10.10.0.0/16"
  instances      = var.primary_instances
  vm_size        = var.vm_size
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))
  dns_label      = "${local.unique}-primary"
  tags           = var.tags
}

module "secondary" {
  source = "./modules/regional-stack"

  name           = var.name
  role           = "secondary"
  location       = var.secondary_location
  address_space  = "10.11.0.0/16"
  instances      = var.secondary_instances
  vm_size        = var.vm_size
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))
  dns_label      = "${local.unique}-secondary"
  tags           = var.tags
}
