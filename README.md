# OCI Always Free Autonomous AI Database

This Terraform project creates one OCI Autonomous Database OLTP workload and
sets `is_free_tier = true` to request the **Always Free** shape. OCI controls the
fixed compute and storage for Always Free databases; Terraform does not request
paid scaling. Free-tier eligibility does not guarantee capacity in your region
or that your account will never incur charges. Check your tenancy's current
Always Free limits and billing before applying.

The GitHub Actions workflow is manually triggered and applies the Terraform
configuration. Terraform state is stored in a pre-existing OCI Object Storage
bucket using its S3-compatible API.

## Prerequisites

- An OCI tenancy and user with an API signing key.
- IAM policies that allow the user to manage Autonomous Databases in the target
  compartment and read the required tenancy/compartment metadata.
- A pre-created OCI Object Storage bucket for Terraform state. Create it in the
  Object Storage compartment designated for S3-compatible API access. Keep the
  bucket private; OCI encrypts Object Storage data at rest by default.
- A Customer Secret Key for the OCI user, used by Terraform's S3 backend.
- Terraform 1.10 or later for local use.

The state bucket is separate from the database, and its storage is subject to
your tenancy's Object Storage limits and billing terms.

## Configure GitHub

Add these **repository secrets** under **Settings → Secrets and variables →
Actions → Secrets**:

| Secret | Value |
| --- | --- |
| `OCI_TENANCY_OCID` | Tenancy OCID |
| `OCI_USER_OCID` | OCI user OCID |
| `OCI_FINGERPRINT` | API signing key fingerprint |
| `OCI_PRIVATE_KEY` | Full PEM private-key contents |
| `OCI_PRIVATE_KEY_PASSWORD` | Private-key passphrase, or an empty value if unencrypted |
| `AUTONOMOUS_DB_ADMIN_PASSWORD` | New database administrator password |
| `OCI_CUSTOMER_SECRET_KEY_ID` | Customer Secret Key access key |
| `OCI_CUSTOMER_SECRET_KEY` | Customer Secret Key secret |

Add these **repository variables** under **Settings → Secrets and variables →
Actions → Variables**:

| Variable | Value |
| --- | --- |
| `OCI_REGION` | Region identifier, for example `us-ashburn-1` |
| `OCI_COMPARTMENT_OCID` | Compartment OCID for the database |
| `OCI_OBJECT_STORAGE_NAMESPACE` | Object Storage namespace |
| `OCI_TERRAFORM_STATE_BUCKET` | Existing private bucket name |

The API-key user needs permission to manage the database in the target
compartment. The Customer Secret Key user needs permission to list the state
bucket and read/write its objects. Scope policies to the relevant compartment
and bucket where possible.

## Deploy

1. Push this project to GitHub and configure the secrets and variables above.
2. In the repository, open **Actions → Deploy OCI Autonomous AI Database →
   Run workflow**.
3. Review the run logs and Terraform outputs. The database administrator
   password and OCI signing key are passed as GitHub secrets and are not
   printed as Terraform outputs.

Every workflow run plans and applies the current configuration. Terraform state
is kept at `terraform-oci-database/terraform.tfstate` in the configured bucket.
Do not delete or share the state object; Terraform state can contain sensitive
values, including the database administrator password.

To delete the database, run `terraform destroy` from a trusted local machine
after configuring the same OCI credentials and S3-compatible backend. Review
the plan before confirming destruction.
