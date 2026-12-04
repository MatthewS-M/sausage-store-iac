output "vm_dev_name" {
  description = "Dev VM name"
  value       = yandex_compute_instance.vm_dev.name
}

output "vm_dev_id" {
  description = "Dev VM ID"
  value       = yandex_compute_instance.vm_dev.id
}

output "vm_dev_external_ip" {
  description = "Dev VM public IP"
  value       = yandex_compute_instance.vm_dev.network_interface[0].nat_ip_address
}

output "vm_prod_name" {
  description = "Prod VM name"
  value       = yandex_compute_instance.vm_prod.name
}

output "vm_prod_id" {
  description = "Prod VM ID"
  value       = yandex_compute_instance.vm_prod.id
}

output "vm_prod_external_ip" {
  description = "Prod VM public IP"
  value       = yandex_compute_instance.vm_prod.network_interface[0].nat_ip_address
}

output "security_group_id" {
  description = "Security group ID"
  value       = yandex_vpc_security_group.infra_sg.id
}

output "security_group_name" {
  description = "Security group name"
  value       = yandex_vpc_security_group.infra_sg.name
}

output "vault_address" {
  description = "Vault address on the dev VM"
  value       = "http://${yandex_compute_instance.vm_dev.network_interface[0].nat_ip_address}:${var.ingress_ports["vault"]}"
}
