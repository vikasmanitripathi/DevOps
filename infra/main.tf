terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_network" "vpc" {
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = var.subnetwork_name
  ip_cidr_range = var.cidr_range
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_firewall" "allow_http" {
  name    = "allow-http-https"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server", "https-server"]
}

resource "google_storage_bucket" "app_bucket" {
  name                        = var.bucket_name
  location                    = var.bucket_location
  storage_class               = var.bucket_storage_class
  uniform_bucket_level_access = true
  force_destroy               = true

  labels = {
    environment = "dev"
    managed_by  = "terraform"
  }
}

resource "google_compute_instance" "web_vm" {
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["http-server", "https-server"]

  boot_disk {
    initialize_params {
      image = var.image
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = google_compute_network.vpc.name
    subnetwork = google_compute_subnetwork.subnet.name

    access_config {
      // Ephemeral public IP
    }
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl restart nginx
    echo "<h1>Hello from ${var.vm_name}</h1>" > /var/www/html/index.html
  EOT
}

resource "google_compute_instance_template" "nginx_template" {
  name_prefix  = "nginx-template-"
  machine_type = var.machine_type

  disk {
    source_image = var.image
    auto_delete  = true
    boot         = true
  }

  network_interface {
    network    = google_compute_network.vpc.name
    subnetwork = google_compute_subnetwork.subnet.name
  }

  tags = ["http-server", "https-server"]

  metadata_startup_script = <<-EOT
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl restart nginx
    echo "<h1>Hello from ${var.mig_name}</h1>" > /var/www/html/index.html
  EOT
}

resource "google_compute_region_instance_group_manager" "nginx_mig" {
  name               = var.mig_name
  region             = var.region
  base_instance_name = "nginx-vmss"
  target_size        = var.mig_target_size

  version {
    instance_template = google_compute_instance_template.nginx_template.id
  }

  named_port {
    name = "http"
    port = 80
  }
}

output "single_vm_external_ip" {
  value = google_compute_instance.web_vm.network_interface[0].access_config[0].nat_ip
}

output "managed_instance_group_self_link" {
  value = google_compute_region_instance_group_manager.nginx_mig.self_link
}

output "storage_bucket_name" {
  value = google_storage_bucket.app_bucket.name
}
