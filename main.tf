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

  network            = google_compute_network.main.self_link
  subnetwork         = google_compute_subnetwork.main.self_link
  assign_external_ip = var.assign_external_ip

  startup_script = (
    var.enable_swap
    ? <<-EOF
      #!/usr/bin/env bash
      set -euo pipefail
      if [ ! -f /swapfile ]; then
        fallocate -l 1G /swapfile
        chmod 600 /swapfile
        mkswap /swapfile
        swapon /swapfile
        echo '/swapfile none swap sw 0 0' >> /etc/fstab
      fi
    EOF
    : null
  )

  labels = {
    managed_by = "terraform"
    project    = "free-tier-vm"
  }

  network_tags = ["free-tier-vm"]
}

resource "google_compute_network" "main" {
  name                    = "free-tier-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  name                     = "free-tier-subnet"
  region                   = var.region
  network                  = google_compute_network.main.id
  ip_cidr_range            = "10.10.0.0/24"
  private_ip_google_access = true
}

resource "google_compute_firewall" "iap_ssh" {
  name    = "allow-iap-ssh"
  network = google_compute_network.main.name

  direction = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["free-tier-vm"]
}