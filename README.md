# GCP DevOps pipeline for Nginx VM and VMSS-style provisioning

This workspace contains a simple Google Cloud DevOps pipeline that:

1. Provisions a single Debian VM in GCP
2. Installs and starts Nginx via a startup script
3. Provisions a managed instance group (GCP equivalent of VMSS) with the same Nginx setup

## Quickstart

- Copy `infra/terraform.tfvars.example` to `infra/terraform.tfvars` and edit values.
- Use Terraform locally (see below) or create a Cloud Build trigger to run `cloudbuild.yaml`.

## Files

- `cloudbuild.yaml` - Cloud Build pipeline for Terraform apply
- `infra/main.tf` - Terraform resources for VPC, VM, firewall, and managed instance group
- `infra/variables.tf` - Variable definitions
- `infra/terraform.tfvars.example` - Example input values

## Prerequisites

- A GCP project with billing enabled
- Cloud Build API enabled
- Terraform (recommended v1.0+ for best compatibility)
- `gcloud` CLI authenticated to the target project
- A service account for Cloud Build with these minimum roles:
  - Compute Admin
  - Service Account User
  - Network Admin
  - Viewer

## Enable required APIs

```bash
gcloud services enable compute.googleapis.com cloudbuild.googleapis.com
```

## Configuration

Edit `infra/terraform.tfvars` (copy from `infra/terraform.tfvars.example`) to supply project, region, zone, and other values used by the Terraform configuration.

## Local Terraform usage

From the repository root:

```bash
cd DevOps
cp infra/terraform.tfvars.example infra/terraform.tfvars
# edit infra/terraform.tfvars with your values
terraform -chdir=infra init
terraform -chdir=infra plan
terraform -chdir=infra apply
```

## Cloud Build usage

Create a Cloud Build trigger against this repository and point it at `cloudbuild.yaml`. If you prefer manual runs, you can start builds with:

```bash
gcloud builds submit --config cloudbuild.yaml .
```

Optional substitutions (override defaults):

- `_REGION=us-central1`
- `_ZONE=us-central1-a`

## Cleanup

To remove resources created by Terraform:

```bash
cd DevOps/infra
terraform destroy
```

Also remove any Cloud Build triggers you created in the Cloud Console.

## Security notes

- The example firewall configuration allows inbound HTTP/HTTPS from anywhere for testing — tighten this for production.
- Grant the Cloud Build service account least privilege required for automation.

## Notes

- The single VM is created as a standalone instance with Nginx installed via a startup script.
- The VMSS-style deployment is implemented with a Google Managed Instance Group using an instance template.

If you'd like, I can also:

- Add a `Makefile` with common commands (`init`, `plan`, `apply`, `destroy`).
- Add a short diagram or example expected outputs.

---

