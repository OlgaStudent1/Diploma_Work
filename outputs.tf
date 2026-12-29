output "bastion_a_public_ip" {
  description = "Public IP of bastion-a"
  value       = yandex_compute_instance.bastion_a.network_interface[0].nat_ip_address
}

output "bastion_a_private_ip" {
  description = "Private IP of bastion-a"
  value       = yandex_compute_instance.bastion_a.network_interface[0].ip_address
}

output "bastion_d_public_ip" {
  description = "Public IP of bastion-d"
  value       = yandex_compute_instance.bastion_d.network_interface[0].nat_ip_address
}

output "bastion_d_private_ip" {
  description = "Private IP of bastion-d"
  value       = yandex_compute_instance.bastion_d.network_interface[0].ip_address
}
