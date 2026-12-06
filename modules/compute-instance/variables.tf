variable "name" {
  description = "Name of the Compute Engine instance"
  type        = string
}

variable "machine_type" {
  description = "Compute Engine machine type"
  type        = string
  default     = "e2-micro"
}

variable "zone" {
  description = "GCP zone where the instance will be deployed"
  type        = string
}

variable "boot_disk_image" {
  description = "Boot disk operating system image"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
}

variable "boot_disk_size" {
  description = "Boot disk size in GB"
  type        = number
  default     = 30

  validation {
    condition     = var.boot_disk_size > 0 && var.boot_disk_size <= 30
    error_message = "Boot disk size must be between 1 and 30 GB."
  }
}

variable "labels" {
  description = "Labels assigned to the VM"
  type        = map(string)
  default     = {}
}

variable "network_tags" {
  description = "Network tags assigned to the VM"
  type        = list(string)
  default     = []
}

variable "network" {
  description = "VPC network self-link"
  type        = string
}

variable "subnetwork" {
  description = "Subnet self-link"
  type        = string
}

variable "assign_external_ip" {
  description = "Whether to attach an ephemeral external IPv4 address (Standard tier)"
  type        = bool
  default     = false
}

variable "startup_script" {
  description = "Optional startup script to run on boot"
  type        = string
  default     = null
}