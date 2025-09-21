# Variables for Arrakis GCP Deployment

variable "project_id" {
  description = "The GCP project ID where resources will be created"
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID cannot be empty."
  }
}

variable "region" {
  description = "The GCP region for resources"
  type        = string
  default     = "us-central1"
  validation {
    condition = contains([
      "us-central1", "us-east1", "us-east4", "us-west1", "us-west2", "us-west3", "us-west4",
      "europe-west1", "europe-west2", "europe-west3", "europe-west4", "europe-west6",
      "asia-east1", "asia-northeast1", "asia-southeast1", "australia-southeast1"
    ], var.region)
    error_message = "Region must be a valid GCP region."
  }
}

variable "zone" {
  description = "The GCP zone for the VM instance"
  type        = string
  default     = "us-central1-a"
}

variable "vm_name" {
  description = "Name for the Arrakis VM instance"
  type        = string
  default     = "arrakis-sandbox"
  validation {
    condition     = length(var.vm_name) > 0 && length(var.vm_name) <= 63
    error_message = "VM name must be between 1 and 63 characters."
  }
}

variable "name_suffix" {
  description = "Suffix to append to resource names for uniqueness"
  type        = string
  default     = "vm"
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
  default     = "sandbox"
}

variable "machine_type" {
  description = "The GCE machine type for the VM instance"
  type        = string
  default     = "n1-standard-1"
  validation {
    condition = contains([
      "n1-standard-1", "n1-standard-2", "n1-standard-4", "n1-standard-8",
      "n2-standard-2", "n2-standard-4", "n2-standard-8",
      "e2-standard-2", "e2-standard-4", "e2-standard-8"
    ], var.machine_type)
    error_message = "Machine type must be a valid GCE machine type that supports nested virtualization."
  }
}

variable "boot_disk_image" {
  description = "The boot disk image for the VM instance"
  type        = string
  default     = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2204-lts"
}

variable "boot_disk_size" {
  description = "Size of the boot disk in GB"
  type        = number
  default     = 20
  validation {
    condition     = var.boot_disk_size >= 10 && var.boot_disk_size <= 1000
    error_message = "Boot disk size must be between 10 and 1000 GB."
  }
}

variable "boot_disk_type" {
  description = "Type of the boot disk"
  type        = string
  default     = "pd-standard"
  validation {
    condition     = contains(["pd-standard", "pd-balanced", "pd-ssd"], var.boot_disk_type)
    error_message = "Boot disk type must be pd-standard, pd-balanced, or pd-ssd."
  }
}

variable "network_tag" {
  description = "Network tag for firewall rules"
  type        = string
  default     = "allow-ingress-ports"
}

variable "login_user_groups" {
  description = "List of user group emails allowed to login to the VM"
  type        = list(string)
  default     = []
}

variable "login_admin_groups" {
  description = "List of user group emails allowed admin access to the VM"
  type        = list(string)
  default     = []
}

variable "allowed_cidrs" {
  description = "List of CIDR blocks allowed to access the VM"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
