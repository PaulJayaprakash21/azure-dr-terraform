variable "subscription_id" {
  description = "Azure subscription to deploy into."
  type        = string
}

variable "name" {
  description = "Short prefix used in resource names."
  type        = string
  default     = "drdemo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,9}$", var.name))
    error_message = "Use 3 to 10 lowercase letters or numbers, starting with a letter."
  }
}

variable "primary_location" {
  description = "Region that serves traffic normally."
  type        = string
  default     = "canadacentral"
}

variable "secondary_location" {
  description = "Region that takes over during a failover."
  type        = string
  default     = "canadaeast"
}

variable "primary_instances" {
  description = "VM count in the primary region."
  type        = number
  default     = 2
}

variable "secondary_instances" {
  description = "VM count kept warm in the secondary region. failover.sh scales it up."
  type        = number
  default     = 1
}

variable "vm_size" {
  description = "VM size used in both regions."
  type        = string
  default     = "Standard_B1s"
}

variable "ssh_public_key_path" {
  description = "Public key for the VM admin user."
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "alert_email" {
  description = "Address that is told when a region goes unhealthy."
  type        = string
}

variable "tags" {
  type = map(string)
  default = {
    project    = "azure-dr"
    managed_by = "terraform"
  }
}
