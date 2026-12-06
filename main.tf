provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

module "compute_instance" {
  source = "./modules/compute-instance"

  name            = "free-tier-vm"
  machine_type    = "e2-micro"
  zone            = var.zone
  boot_disk_size  = 30
  boot_disk_image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"

  labels = {
    managed_by = "terraform"
    project    = "free-tier-vm"
  }

  network_tags = ["free-tier-vm"]
}