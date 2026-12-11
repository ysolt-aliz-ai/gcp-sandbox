terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0, < 8.0"
    }
  }

  # Uncomment and set a bucket to keep state in GCS instead of locally.
  # backend "gcs" {
  #   bucket = "onesbx-hu-brandbox-tst-app-1-tfstate"
  #   prefix = "jumphost"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}
