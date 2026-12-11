project_id = "onesbx-hu-brandbox-tst-app-1"
region     = "europe-west1"
zone       = "europe-west1-b"

# Set these to your existing VPC / subnet if the project has no "default" network.
network    = "default"
subnetwork = "default"

assign_public_ip = true

iap_users = [
  "user:zsolt.molnar@aliz.ai",
]
