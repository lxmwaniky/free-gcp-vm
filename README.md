# Free GCP VM (Terraform)

Minimal Terraform configuration to provision a Google Cloud **Always Free** `e2-micro` VM inside a custom VPC with IAP-tunneled SSH and OS Login.

> **Disclaimer & Official Terms:** Google Cloud Free Tier eligibility, quotas, regional rules, and billing behavior (including external IPv4 pricing and network egress allowances) are governed by Google Cloud's terms and can change over time or vary by account. Always verify the current limits and set a **GCP Billing Budget alert** (for example, `$0.01` or `$1`) before deploying:
> - [Google Cloud Free Program (Always Free & Free Trial)](https://cloud.google.com/free)
> - [Always Free Usage Limits & Compute Engine Rules](https://cloud.google.com/free/docs/free-cloud-features)
> - [Google Cloud Terms of Service](https://cloud.google.com/terms/)

---

## What It Creates

- **VPC & Subnet:** Custom VPC (`free-tier-vpc`) and subnet (`10.10.0.0/24`) with Private Google Access enabled.
- **Firewall:** Ingress TCP port `22` allowed **only** from Google IAP's IP range (`35.235.240.0/20`) targeting tag `free-tier-vm`.
- **Compute Instance:** One `e2-micro` VM (`free-tier-vm`) in `us-central1-a` running Ubuntu 24.04 LTS on a `30` GB `pd-standard` boot disk, with OS Login enabled and an optional 1 GB swap file.

---

## Prerequisites

1. **Terraform** `>= 1.9.0` and the **Google Cloud CLI** (`gcloud`) authenticated (`gcloud auth application-default login`).
2. A **GCP project** linked to an active billing account (required by GCP even for Always Free resources).
3. **APIs enabled** on the project:
   ```bash
   gcloud services enable compute.googleapis.com iap.googleapis.com --project=YOUR_PROJECT_ID
   ```
4. **IAM permissions** for your user to SSH via IAP + OS Login:
   - `roles/iap.tunnelResourceAccessor`
   - `roles/compute.osLogin` (or `roles/compute.osAdminLogin` for `sudo`)

---

## Quick Start

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set project_id

terraform init
terraform plan
terraform apply
```

Connect using the printed `ssh_command` output:

```bash
terraform output -raw ssh_command
```

---

## Design Decisions & Trade-offs

### 1. `e2-micro`, `us-central1`, and `30 GB` `pd-standard`
- **Decision:** Defaults are locked to `e2-micro`, `us-central1` (validated against `us-central1`, `us-west1`, `us-east1`), and `30` GB of `pd-standard` disk.
- **Trade-off:** GCP defaults new VMs to `pd-balanced` or `pd-ssd`, and allows deploying in any region—either of which triggers charges. Enforcing `pd-standard` (`<= 30` GB) and Always Free US regions prevents accidental bills, at the cost of slower disk I/O and higher latency if you are physically far from the US.

### 2. No External IP by Default (`assign_external_ip = false`)
- **Decision:** The VM starts with **only an internal IP** and `private_ip_google_access = true` on the subnet. Setting `assign_external_ip = true` attaches an ephemeral external IPv4 using the **`STANDARD`** network tier.
- **Trade-off:**
  - **Without an external IP (`false`):** Zero public internet exposure and zero risk of external IPv4 or internet egress charges, and IAP SSH still works. **However, the VM has no outbound internet access** (`apt update`, `git clone`, `curl`, etc. will fail) because Cloud NAT is intentionally omitted (Cloud NAT is not free).
  - **With an external IP (`true`):** Gives the VM outbound internet access and uses `STANDARD` network tier (which provides a much higher free monthly egress cap—up to 200 GB/month vs. 1 GB/month on `PREMIUM`). Check GCP's current external IPv4 billing rules for Always Free VMs before enabling if strict `$0.00` billing is required.

### 3. IAP SSH + OS Login Instead of Public Port `22`
- **Decision:** SSH is only allowed from `35.235.240.0/20` (Identity-Aware Proxy) with `enable-oslogin = "TRUE"`.
- **Trade-off:** You must connect through `gcloud compute ssh --tunnel-through-iap` and have the IAP/OS Login IAM roles mentioned above. In return, you never expose SSH to `0.0.0.0/0` or manage static SSH keys in instance metadata.

### 4. 1 GB Swap File (`enable_swap = true`)
- **Decision:** A small startup script creates `/swapfile` (1 GB) on boot.
- **Trade-off:** Uses 1 GB of the 30 GB disk and writes to slow `pd-standard` storage under memory pressure, but significantly reduces out-of-memory crashes on an `e2-micro` (which only has 1 GB RAM) during `apt` upgrades or light builds.

### 5. Keeping the Default Service Account & Root Layout Simple
- **Decision:** Networking resources remain in [main.tf](main.tf) and the VM uses the project's default Compute Engine service account rather than provisioning custom IAM service accounts, API enablement, or Cloud Monitoring resources.
- **Trade-off:** Keeps the Terraform footprint minimal and easy to tear down (`terraform destroy`), though if you plan to host internet-facing services on the VM you should replace the default service account with a dedicated least-privilege one.
