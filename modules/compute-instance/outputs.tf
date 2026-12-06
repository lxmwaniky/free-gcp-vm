output "instance_name" {
  description = "Name of the created VM"
  value       = google_compute_instance.this.name
}

output "instance_id" {
  description = "ID of the created VM"
  value       = google_compute_instance.this.instance_id
}

output "internal_ip" {
  description = "Internal IP address of the VM"
  value       = google_compute_instance.this.network_interface[0].network_ip
}

output "external_ip" {
  description = "External IP address of the VM (null if none assigned)"
  value       = try(google_compute_instance.this.network_interface[0].access_config[0].nat_ip, null)
}