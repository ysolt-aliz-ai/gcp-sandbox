# ---------------------------------------------------------------------------
# Cloud DNS response policy: resolve *.googleapis.com to restricted.googleapis.com
# (199.36.153.4/30) for VMs on the network, so Google API calls use Google's
# private VIP instead of public addresses.
# ---------------------------------------------------------------------------
resource "google_dns_response_policy" "googleapis" {
  project              = var.project_id
  response_policy_name = "${var.network}-googleapis-restricted"
  description          = "Route Google API hostnames to the restricted VIP"

  networks {
    network_url = local.network_id
  }

  depends_on = [google_project_service.apis]
}

resource "google_dns_response_policy_rule" "googleapis_wildcard" {
  project         = var.project_id
  response_policy = google_dns_response_policy.googleapis.response_policy_name
  rule_name       = "googleapis-wildcard"
  dns_name        = "*.googleapis.com."

  local_data {
    local_datas {
      name    = "*.googleapis.com."
      type    = "CNAME"
      ttl     = 300
      rrdatas = ["restricted.googleapis.com."]
    }
  }
}

resource "google_dns_response_policy_rule" "restricted_googleapis" {
  project         = var.project_id
  response_policy = google_dns_response_policy.googleapis.response_policy_name
  rule_name       = "restricted-googleapis"
  dns_name        = "restricted.googleapis.com."

  local_data {
    local_datas {
      name    = "restricted.googleapis.com."
      type    = "A"
      ttl     = 300
      rrdatas = ["199.36.153.4", "199.36.153.5", "199.36.153.6", "199.36.153.7"]
    }
  }
}
