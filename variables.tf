variable "project_id" {
  description = "GCP project to deploy the jumphost into."
  type        = string
  default     = "onesbx-hu-brandbox-tst-app-1"
}

variable "region" {
  description = "Region for the jumphost."
  type        = string
  default     = "europe-central2"
}

variable "zone" {
  description = "Zone for the jumphost."
  type        = string
  default     = "europe-central2-a"
}

variable "name" {
  description = "Name of the jumphost VM (also used as a prefix for related resources)."
  type        = string
  default     = "jumphost"
}

variable "machine_type" {
  description = "Machine type for the jumphost."
  type        = string
  default     = "e2-small"
}

variable "image" {
  description = "Boot disk image."
  type        = string
  default     = "debian-cloud/debian-13"
}

variable "disk_size_gb" {
  description = "Boot disk size in GB."
  type        = number
  default     = 20
}

variable "network" {
  description = "Name or self link of the VPC network the jumphost attaches to."
  type        = string
  default     = "default"
}

variable "subnetwork" {
  description = "Name or self link of the subnetwork. Must be in var.region."
  type        = string
  default     = "default"
}

variable "create_network" {
  description = "Create the VPC and subnet named by var.network / var.subnetwork. Set false to use existing ones."
  type        = bool
  default     = true
}

variable "subnet_cidr" {
  description = "CIDR range of the subnet created when create_network is true (10.186.0.0/20 is GCP's usual default for europe-central2)."
  type        = string
  default     = "10.186.0.0/20"
}

variable "create_nat" {
  description = "Create a Cloud Router + Cloud NAT so VMs without external IPs can reach the internet."
  type        = bool
  default     = true
}

variable "assign_public_ip" {
  description = "Give the VM an external IP. Leave false and connect through IAP."
  type        = bool
  default     = false
}

variable "claude_code_version" {
  description = "Claude Code version installed natively on the jumphost (e.g. 2.1.89)."
  type        = string
  default     = "2.1.89"
}

variable "sa_project_roles" {
  description = "Project-level roles granted to the jumphost service account."
  type        = list(string)
  default     = ["roles/owner"]
}

variable "iap_users" {
  description = "Principals allowed to SSH to the jumphost through IAP, e.g. [\"user:jane@example.com\", \"group:admins@example.com\"]."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels applied to the VM and disk."
  type        = map(string)
  default = {
    role        = "jumphost"
    environment = "tst"
    managed-by  = "terraform"
  }
}
