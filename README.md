# Nginx AMIs with Packer and Terraform

This example builds two Amazon Machine Images (AMIs) with Nginx installed:

- Amazon Linux 2023 (x86_64)
- Ubuntu 24.04 LTS (x86_64)

Terraform can then launch an EC2 instance from each AMI in an existing VPC and
subnet. The shared security group allows inbound HTTP on port 80; it does not
allow SSH.

## Prerequisites

- Packer and Terraform installed
- AWS credentials configured for the AWS CLI or environment
- AWS permissions to build/register AMIs and launch EC2 instances
- An existing VPC and a subnet with a route to the internet
- An S3 bucket for Terraform state, with versioning enabled

## Build the AMIs

From the repository root:

```sh
cd packer
packer init .
packer validate .
packer build .
```

Packer builds both AMIs in the configured region (default: `us-east-1`) and
prints their AMI IDs. To choose another region or build instance size:

```sh
packer build -var 'aws_region=us-west-2' -var 'instance_type=t3.small' .
```

## Launch instances manually

Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars`, then
replace the example AMI IDs with the IDs printed by Packer and set the region,
VPC ID, and subnet ID. These are Terraform input variables in the tfvars file,
so no GitHub configuration is needed to run Terraform locally. The subnet must
have a route to an internet gateway for the public website URLs to work.

Copy `terraform/backend.hcl.example` to `terraform/backend.hcl`. It is
preconfigured with the provided state bucket in `us-east-1`; change these if
you use another bucket or region. Backend configuration is separate from
Terraform input variables, because Terraform must know where state lives before
it can load the configuration.

From the repository root:

```sh
terraform -chdir=terraform init -backend-config=backend.hcl
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Terraform outputs instance IDs, public IPs, and website URLs keyed by operating
system. When finished, run `terraform -chdir=terraform destroy` to remove the
instances and security group. AMIs created by Packer remain in your AWS account
and may be deregistered separately when no longer needed.

## GitHub Actions

The **CI** workflow runs automatically for pushes to `main` and `feature/**`
branches and for pull requests targeting `main`. It runs the unit tests,
ShellCheck, Packer formatting and validation, and Terraform formatting and
validation. These checks do not use AWS credentials or create cloud resources.

The **Build and deploy Nginx AMIs** workflow is manually triggered from the
Actions tab. It runs the installer tests, builds both AMIs, extracts their IDs
from the Packer manifest, then runs Terraform format, validation, and plan. Set
the workflow's `apply` input to `true` to apply that plan and launch both EC2
instances. Supply the AWS region, VPC ID, subnet ID, and state bucket as inputs
when starting the workflow. It writes the region, VPC, subnet, and generated AMI
IDs to a temporary Terraform variable file, following the same variables used
in the local `terraform.tfvars` example.

Configure these repository secrets before running the workflow:

- **Actions secret `AWS_ROLE_ARN`**: IAM role ARN trusted for GitHub OIDC
  (recommended). The role trust policy must allow this repository's GitHub
  Actions identity to assume it.

Alternatively, configure **Actions secrets** `AWS_ACCESS_KEY_ID` and
`AWS_SECRET_ACCESS_KEY`. For temporary STS credentials, also set
`AWS_SESSION_TOKEN`. If `AWS_ROLE_ARN` is present, the workflow uses OIDC;
otherwise it uses the access-key secrets. Add repository secrets under
**Settings → Secrets and variables → Actions → Repository secrets** so they
are available to both the `terraform-plan` and `production` environments.

Use an IAM identity with permissions for Packer image builds, EC2 and security
group management, and access to the state bucket (including S3 state locking).
Restrict the OIDC trust policy to this repository. Long-lived access keys are
less secure than OIDC and should be avoided when role assumption is available.
Configure required reviewers on the GitHub `production` environment to gate
workflow runs with `apply=true`.

The workflow manages two billable EC2 instances when apply is enabled. Run
`terraform destroy` with the same backend configuration to remove them.

## Run tests

The installer tests mock package managers and system services, so they do not
require AWS access or root privileges:

```sh
python3 -m unittest discover -s tests -v
```

## Run locally with Floci

The separate [`floci/`](floci/) example includes equivalent Packer HCL2 and
JSON templates plus Terraform configuration to build and launch both local
Nginx AMIs using the Floci AWS emulator.
