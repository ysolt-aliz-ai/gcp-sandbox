output "instance_name" {
  value = google_compute_instance.jumphost.name
}

output "internal_ip" {
  value = google_compute_instance.jumphost.network_interface[0].network_ip
}

output "service_account_email" {
  value = google_service_account.jumphost.email
}

output "ssh_command" {
  description = "Connect through IAP."
  value       = "gcloud compute ssh ${google_compute_instance.jumphost.name} --project ${var.project_id} --zone ${var.zone} --tunnel-through-iap"
}
