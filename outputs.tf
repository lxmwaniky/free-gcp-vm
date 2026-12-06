output "instance_name" {
  description = "Created VM name"
  value       = module.compute_instance.instance_name
}

output "internal_ip" {
  description = "VM internal IP"
  value       = module.compute_instance.internal_ip
}

output "external_ip" {
  description = "VM external IP"
  value       = module.compute_instance.external_ip
}