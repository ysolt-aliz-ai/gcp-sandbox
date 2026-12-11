locals {
  network_tag = "${var.name}-iap-ssh"

  # Runs as root on every boot. Installs git from apt and Claude Code via the
  # native installer into /opt, exposing the binary system-wide at /usr/local/bin/claude.
  startup_script = <<-EOT
    #!/bin/bash
    set -euo pipefail

    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y git

    CLAUDE_CODE_VERSION="${var.claude_code_version}"
    CLAUDE_CODE_HOME=/opt/claude-code
    if ! "$CLAUDE_CODE_HOME/.local/bin/claude" --version 2>/dev/null | grep -q "$CLAUDE_CODE_VERSION"; then
      mkdir -p "$CLAUDE_CODE_HOME"
      curl -fsSL https://claude.ai/install.sh | HOME="$CLAUDE_CODE_HOME" bash -s "$CLAUDE_CODE_VERSION"
      chmod -R a+rX "$CLAUDE_CODE_HOME"
    fi
    ln -sfn "$CLAUDE_CODE_HOME/.local/bin/claude" /usr/local/bin/claude
  EOT
}

# ---------------------------------------------------------------------------
# APIs
# ---------------------------------------------------------------------------
resource "google_project_service" "apis" {
  for_each = toset([
    "compute.googleapis.com",
    "iap.googleapis.com",
    "oslogin.googleapis.com",
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# ---------------------------------------------------------------------------
# Service account attached to the VM
# ---------------------------------------------------------------------------
resource "google_service_account" "jumphost" {
  project      = var.project_id
  account_id   = "${var.name}-sa"
  display_name = "Jumphost VM service account"
  description  = "Attached to the ${var.name} VM. Holds: ${join(", ", var.sa_project_roles)}"
}

# Owner (by default) on the whole project.
resource "google_project_iam_member" "jumphost_sa_roles" {
  for_each = toset(var.sa_project_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.jumphost.email}"
}

# ---------------------------------------------------------------------------
# Firewall: SSH only from Google's IAP TCP forwarding range
# ---------------------------------------------------------------------------
resource "google_compute_firewall" "iap_ssh" {
  project   = var.project_id
  name      = "${var.name}-allow-iap-ssh"
  network   = local.network_id
  direction = "INGRESS"
  priority  = 1000

  source_ranges = ["35.235.240.0/20"]
  target_tags   = [local.network_tag]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  depends_on = [google_project_service.apis]
}

# ---------------------------------------------------------------------------
# Jumphost VM
# ---------------------------------------------------------------------------
resource "google_compute_instance" "jumphost" {
  project      = var.project_id
  name         = var.name
  zone         = var.zone
  machine_type = var.machine_type
  tags         = [local.network_tag]
  labels       = var.labels

  boot_disk {
    initialize_params {
      image  = var.image
      size   = var.disk_size_gb
      type   = "pd-balanced"
      labels = var.labels
    }
  }

  network_interface {
    network    = local.network_id
    subnetwork = local.subnetwork_id

    dynamic "access_config" {
      for_each = var.assign_public_ip ? [1] : []
      content {}
    }
  }

  service_account {
    email  = google_service_account.jumphost.email
    scopes = ["cloud-platform"]
  }

  metadata = {
    enable-oslogin         = "TRUE"
    block-project-ssh-keys = "TRUE"
    startup-script         = local.startup_script
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  allow_stopping_for_update = true

  depends_on = [
    google_project_service.apis,
    google_project_iam_member.jumphost_sa_roles,
  ]
}

# ---------------------------------------------------------------------------
# Who may reach the VM: IAP tunnel + OS Login (admin = sudo)
# ---------------------------------------------------------------------------
resource "google_project_iam_member" "iap_tunnel_users" {
  for_each = toset(var.iap_users)

  project = var.project_id
  role    = "roles/iap.tunnelResourceAccessor"
  member  = each.value
}

resource "google_compute_instance_iam_member" "os_admin_login" {
  for_each = toset(var.iap_users)

  project       = var.project_id
  zone          = var.zone
  instance_name = google_compute_instance.jumphost.name
  role          = "roles/compute.osAdminLogin"
  member        = each.value
}

# Users need to act as the VM's service account to log in to a VM that runs as it.
resource "google_service_account_iam_member" "sa_user" {
  for_each = toset(var.iap_users)

  service_account_id = google_service_account.jumphost.name
  role               = "roles/iam.serviceAccountUser"
  member             = each.value
}
