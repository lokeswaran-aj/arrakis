# Outputs for Arrakis GCP Deployment

output "vm_external_ip" {
  description = "External IP address of the Arrakis VM"
  value       = google_compute_instance.arrakis_vm.network_interface[0].access_config[0].nat_ip
}

output "vm_internal_ip" {
  description = "Internal IP address of the Arrakis VM"
  value       = google_compute_instance.arrakis_vm.network_interface[0].network_ip
}

output "vm_name" {
  description = "Name of the created VM instance"
  value       = google_compute_instance.arrakis_vm.name
}

output "vm_zone" {
  description = "Zone where the VM was created"
  value       = google_compute_instance.arrakis_vm.zone
}

output "vm_machine_type" {
  description = "Machine type of the VM"
  value       = google_compute_instance.arrakis_vm.machine_type
}

output "service_account_email" {
  description = "Email of the service account attached to the VM"
  value       = google_service_account.arrakis_vm_sa.email
}

output "ssh_command" {
  description = "SSH command to connect to the VM"
  value       = "gcloud compute ssh ${google_compute_instance.arrakis_vm.name} --zone=${google_compute_instance.arrakis_vm.zone} --project=${var.project_id}"
}

output "arrakis_rest_server_url" {
  description = "URL to access the Arrakis REST server"
  value       = "http://${google_compute_instance.arrakis_vm.network_interface[0].access_config[0].nat_ip}:7000"
}

output "vnc_access_ports" {
  description = "Port range for VNC access to sandboxes"
  value       = "3000-5000"
}

output "firewall_rules" {
  description = "Created firewall rules"
  value       = module.firewall_rules.firewall_rules_map
}

output "connection_info" {
  description = "Complete connection information for the Arrakis deployment"
  value = {
    external_ip     = google_compute_instance.arrakis_vm.network_interface[0].access_config[0].nat_ip
    internal_ip     = google_compute_instance.arrakis_vm.network_interface[0].network_ip
    ssh_command     = "gcloud compute ssh ${google_compute_instance.arrakis_vm.name} --zone=${google_compute_instance.arrakis_vm.zone} --project=${var.project_id}"
    rest_server_url = "http://${google_compute_instance.arrakis_vm.network_interface[0].access_config[0].nat_ip}:7000"
    vnc_ports       = "3000-5000"
    vm_name         = google_compute_instance.arrakis_vm.name
    zone            = google_compute_instance.arrakis_vm.zone
  }
}
