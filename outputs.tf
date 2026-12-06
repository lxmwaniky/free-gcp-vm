output "instance_name" {
  description = "Created VM name"
  value       = module.compute_instance.instance_name
}

output "internal_ip" {
  description = "VM internal IP"
  value       = module.compute_instance.internal_ip
}

output "external_ip" {
  description = "VM external IP (null when assign_external_ip is false)"
  value       = module.compute_instance.external_ip
}

output "ssh_command" {
  description = "Command to connect via IAP tunnel"
  value       = "gcloud compute ssh ${module.compute_instance.instance_name} --zone=${var.zone} --project=${var.project_id} --tunnel-through-iap"
}