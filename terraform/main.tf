# Arrakis Sandbox Deployment on GCP
# This Terraform configuration deploys the Arrakis sandbox environment on Google Cloud Platform

# Configure the Google Cloud Provider
provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Data source to get the default VPC network
data "google_compute_network" "default" {
  name = "default"
}

# Data source to get the default subnet
data "google_compute_subnetwork" "default" {
  name   = "default"
  region = var.region
}

# Create firewall rules for Arrakis
module "firewall_rules" {
  source  = "r-teller/firewall-rules/google"
  version = "3.0.4"

  project_id  = var.project_id
  network     = data.google_compute_network.default.name
  prefix      = "arrakis"
  environment = var.environment

  firewall_rules = [
    {
      name        = "allow-arrakis-ports"
      description = "Allow TCP ingress on ports 3000-5000 and 7000 for Arrakis sandbox VMs"
      action      = "allow"
      direction   = "INGRESS"
      priority    = 1000
      sources     = ["0.0.0.0/0"]
      targets     = [var.network_tag]
      rules = [
        {
          protocol = "tcp"
          ports    = ["3000-5000", "7000"]
        }
      ]
    },
    {
      name        = "allow-ssh"
      description = "Allow SSH access to Arrakis VMs"
      action      = "allow"
      direction   = "INGRESS"
      priority    = 1000
      sources     = ["0.0.0.0/0"]
      targets     = [var.network_tag]
      rules = [
        {
          protocol = "tcp"
          ports    = ["22"]
        }
      ]
    }
  ]
}

# Create service account for the VM
resource "google_service_account" "arrakis_vm_sa" {
  account_id   = "${var.vm_name}-sa"
  display_name = "Arrakis VM Service Account"
  description  = "Service account for Arrakis sandbox VM"
}

# Grant necessary roles to the service account
resource "google_project_iam_member" "arrakis_vm_sa_roles" {
  for_each = toset([
    "roles/compute.instanceAdmin.v1",
    "roles/storage.objectViewer",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.arrakis_vm_sa.email}"
}

# Create the Arrakis VM instance with nested virtualization
resource "google_compute_instance" "arrakis_vm" {
  name             = "${var.vm_name}-${var.name_suffix}"
  machine_type     = var.machine_type
  zone             = var.zone
  min_cpu_platform = "Intel Haswell" # Based on working StackOverflow example

  # Enable nested virtualization
  advanced_machine_features {
    enable_nested_virtualization = true
  }

  # Shielded VM configuration (matching author's working config)
  shielded_instance_config {
    enable_secure_boot          = false # --no-shielded-secure-boot
    enable_vtpm                 = true  # --shielded-vtpm
    enable_integrity_monitoring = true  # --shielded-integrity-monitoring
  }

  boot_disk {
    initialize_params {
      image = var.boot_disk_image
      size  = var.boot_disk_size
      type  = var.boot_disk_type
    }
  }

  network_interface {
    network    = data.google_compute_network.default.id
    subnetwork = data.google_compute_subnetwork.default.id
    access_config {
      # Ephemeral public IP
    }
  }

  tags = [var.network_tag]

  # Service account
  service_account {
    email = google_service_account.arrakis_vm_sa.email
    scopes = [
      "https://www.googleapis.com/auth/devstorage.read_only",
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring.write",
      "https://www.googleapis.com/auth/service.management.readonly",
      "https://www.googleapis.com/auth/servicecontrol",
      "https://www.googleapis.com/auth/trace.append"
    ]
  }

  # Startup script to install Arrakis
  metadata_startup_script = file("${path.module}/startup-script.sh")

  # Metadata
  metadata = {
    enable-oslogin = "TRUE"
  }

  # Lifecycle
  allow_stopping_for_update = true

  depends_on = [
    module.firewall_rules,
    google_service_account.arrakis_vm_sa,
    google_project_iam_member.arrakis_vm_sa_roles
  ]
}
