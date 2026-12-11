# ---------------------------------------------------------------------------
# "default" VPC (the project didn't get one automatically).
# Custom mode with one subnet in var.region, so Private Google Access can be
# turned on. Set create_network = false to use an existing network instead.
# ---------------------------------------------------------------------------
resource "google_compute_network" "default" {
  count = var.create_network ? 1 : 0

  project                 = var.project_id
  name                    = var.network
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [google_project_service.apis]
}

resource "google_compute_subnetwork" "default" {
  count = var.create_network ? 1 : 0

  project                  = var.project_id
  name                     = var.subnetwork
  region                   = var.region
  network                  = google_compute_network.default[0].id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

# Same as GCP's "default-allow-internal": traffic between VMs in the VPC.
resource "google_compute_firewall" "allow_internal" {
  count = var.create_network ? 1 : 0

  project   = var.project_id
  name      = "${var.network}-allow-internal"
  network   = google_compute_network.default[0].id
  direction = "INGRESS"
  priority  = 65534

  source_ranges = [var.subnet_cidr]

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "icmp"
  }
}

locals {
  network_id    = var.create_network ? google_compute_network.default[0].id : var.network
  subnetwork_id = var.create_network ? google_compute_subnetwork.default[0].id : var.subnetwork
}
