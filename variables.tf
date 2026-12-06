variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region (restricted to Always Free eligible US regions)"
  type        = string
  default     = "us-central1"

  validation {
    condition     = contains(["us-central1", "us-west1", "us-east1"], var.region)
    error_message = "Region must be one of the Always Free eligible regions: us-central1, us-west1, or us-east1."
  }
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "assign_external_ip" {
  description = "Attach an ephemeral Standard-tier external IPv4 address for outbound internet access"
  type        = bool
  default     = false
}

variable "enable_swap" {
  description = "Configure a 1 GB swap file on boot to reduce OOM risk on e2-micro (1 GB RAM)"
  type        = bool
  default     = true
}