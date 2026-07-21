variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Primary GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Primary GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "vm_name" {
  description = "Name of the standalone Nginx VM"
  type        = string
  default     = "nginx-dev-vm"
}

variable "machine_type" {
  description = "Machine type for VM and instance template"
  type        = string
  default     = "e2-medium"
}

variable "network_name" {
  description = "Name of the VPC network"
  type        = string
  default     = "nginx-vpc"
}

variable "subnetwork_name" {
  description = "Name of the subnet"
  type        = string
  default     = "nginx-subnet"
}

variable "cidr_range" {
  description = "CIDR range for the subnet"
  type        = string
  default     = "10.10.0.0/24"
}

variable "mig_name" {
  description = "Name of the managed instance group"
  type        = string
  default     = "nginx-vmss"
}

variable "mig_target_size" {
  description = "Number of instances to run in the managed instance group"
  type        = number
  default     = 2
}

variable "bucket_name" {
  description = "Globally unique name for the GCS bucket"
  type        = string
  default     = "nginx-devops-bucket"
}

variable "bucket_location" {
  description = "Location for the GCS bucket"
  type        = string
  default     = "US"
}

variable "bucket_storage_class" {
  description = "Storage class for the GCS bucket"
  type        = string
  default     = "STANDARD"
}

variable "image" {
  description = "Boot image for the VM and instance template"
  type        = string
  default     = "debian-cloud/debian-12"
}
