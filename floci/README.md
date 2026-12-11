# Floci local Packer and Terraform example

This example uses [Floci](https://floci.io/) to run EC2-shaped instances locally
as Docker containers. It builds Nginx AMIs from Floci's Amazon Linux 2023 and
Ubuntu 24.04 catalog images, then uses Terraform to launch both AMIs.

Floci is an emulator, not a local hypervisor: the guest instances run as Docker
containers and do not provide real EC2 hardware or networking. No AWS account
or credentials are used. Docker and internet access are needed to fetch Floci's
image and the Linux packages installed by Packer.

## Start Floci

From the repository root:

```sh
docker compose -f floci/docker-compose.yml up -d
```

The compose file mounts the Docker socket because Floci uses Docker to run its
EC2 containers. It binds the AWS-compatible API to `localhost:4566`, SSH to
`localhost:2222`, and reserves local application ports `30080`-`30081` for the
two Nginx instances. Mounting the Docker socket gives Floci control of the
Docker daemon; run it only in a trusted local environment.

## Build AMIs with Packer

Both Packer examples use the same Amazon EBS builder and Floci EC2 endpoint.
Packer supports HCL2 and JSON; HCL2 has been its official template format since
Packer 1.7.0 and is recommended. The JSON template is included for compatibility.

### HCL2

```sh
cd floci/packer
packer init nginx.pkr.hcl
packer validate nginx.pkr.hcl
packer build -parallel-builds=1 nginx.pkr.hcl
```

### JSON

JSON templates do not declare plugin requirements, so install the Amazon plugin
once before running the template:

```sh
cd floci/packer
packer plugins install github.com/hashicorp/amazon
packer validate nginx.pkr.json
packer build -parallel-builds=1 nginx.pkr.json
```

The single SSH port in the compose configuration requires sequential builds.
Both templates use `floci/packer/scripts/install-nginx.sh` and write the
resulting AMI IDs to `floci/packer/manifest.json`.

## Launch the built AMIs with Terraform

Copy `floci/terraform/terraform.tfvars.example` to
`floci/terraform/terraform.tfvars`, replacing the placeholders with the AMI IDs
in the Packer manifest. Then run:

```sh
terraform -chdir=floci/terraform init
terraform -chdir=floci/terraform plan
terraform -chdir=floci/terraform apply
```

The Floci-specific Terraform configuration uses local Terraform state and
connects only its EC2 provider endpoint to Floci. It creates a local VPC,
subnet, security group, and one container-backed EC2 instance per AMI. Terraform
outputs the instance IDs and private IPs. Floci logs the host port allocated for
each HTTP service; with the supplied compose settings, open the assigned port
from `http://localhost:30080` or `http://localhost:30081`.

Remove the Terraform-managed instances and network resources with:

```sh
terraform -chdir=floci/terraform destroy
```

Packer-created AMIs remain in Floci after Terraform destroys the instances.
Stop Floci with `docker compose -f floci/docker-compose.yml down`.
