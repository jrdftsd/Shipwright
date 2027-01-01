# Spec 02: Terraform on Floci

## Goal
Describe the server and everything around it in Terraform, then create and destroy it on Floci, a free AWS copy that runs on my own computer. Nothing in this step touches real AWS.

## Requirements

### What Terraform creates
- **Image storage:** one ECR repository named `deploy-api`. Tags cannot be overwritten. `destroy` also deletes the images inside it.
- **Permissions:** one IAM role that only EC2 can use, attached to the server through an instance profile. It allows two things:
  - SSM, through Amazon's ready-made policy `AmazonSSMManagedInstanceCore`
  - Pulling images from the `deploy-api` repository and no other. The ECR login action `ecr:GetAuthorizationToken` must use `*`, because AWS cannot limit it to one repository
- **Firewall:** one security group. In: port 80 from anywhere. Out: everything, because the server must reach ECR and SSM. No port 22.
- **Server:** one `t3.micro` with Amazon Linux 2023, in the default network (VPC)
  - Terraform looks up the newest image by Amazon's public name for it, so the code holds no image ID
  - Encrypted disk
  - The metadata service only answers requests that carry a token (IMDSv2)
  - No SSH key
  - An automatic public address, which changes each session

Terraform prints the repository address, the server ID and the server's public address.

### Keeping it away from real AWS
- The region is `us-east-1`
- The Terraform provider has the Floci address for every service we use (`ec2`, `ecr`, `iam`, `ssm`, `sts`) and the fake keys `test` / `test`, written directly in the code. They are not secrets. With them, `apply` cannot create anything in a real account
- Step 3c changes this to real AWS

### Floci
- It runs from a Docker Compose file, pinned to version `2.8.0`
- It opens three ports, all on `127.0.0.1` only, so other devices cannot reach them:
  - 4566: Floci itself
  - 5100: its ECR helper container. Floci uses the next free port up to 5199 if this one is taken
  - 2200: the fake server's SSH port. Floci always opens it and has no setting to turn it off. Nothing answers there, because the fake server has no SSH program. Floci uses the next free port up to 2299 if this one is taken
- It uses my Docker socket, because each fake server is a real container. That gives Floci full control of Docker on my computer, so I stop it after each session
- It does not open a local port for the server's port 80, because nothing listens there yet
- Its ECR helper container stops when Floci stops
- It keeps everything in memory. Stopping it deletes the fake resources

### Versions
- Terraform `1.17.x`
- AWS provider `6.75.0`. The lock file `.terraform.lock.hcl` is committed
- The state file is never committed

## Files to create or change
- `infra/floci/compose.yaml`: starts Floci
- `infra/providers.tf`: versions, and the connection to Floci
- `infra/main.tf`: the repository, the firewall and the server
- `infra/iam.tf`: the role and its permissions
- `infra/outputs.tf`: what Terraform prints at the end
- `infra/.terraform.lock.hcl`: made by `terraform init`
- `infra/.gitkeep`: deleted, no longer needed
- `README.md`: how to practise on Floci

## Order
1. Write the Compose file and start Floci
2. Write the Terraform files
3. Run `fmt`, `validate` and `plan`
4. Read the plan in simple words
5. Run `apply`, a second `plan`, then `destroy`
6. Update the README

## How I check it
Docker must be running. Run from the project folder in PowerShell.

Start Floci and prepare Terraform:

```
docker compose -f infra/floci/compose.yaml up -d
terraform -chdir=infra init
```

Create and destroy:

| Command | What it should show |
|---|---|
| `terraform -chdir=infra fmt -check` | Nothing |
| `terraform -chdir=infra validate` | `Success!` |
| `terraform -chdir=infra plan` | Only resources to add |
| `terraform -chdir=infra apply` | `Apply complete!` |
| `terraform -chdir=infra plan` | `No changes` |
| `docker ps --filter "label=io.floci.service=ec2"` | One container: the fake server |
| `terraform -chdir=infra destroy` | `Destroy complete!` |
| `terraform -chdir=infra state list` | Nothing |
| `docker ps -a --filter "label=io.floci.service=ec2"` | No containers |

Stop Floci, always after `destroy`:

```
docker compose -f infra/floci/compose.yaml down -v
```

`-v` also deletes Floci's own data volume. One empty Docker network, `floci-aws-vpc-...`, stays behind. Floci removes it the next time it starts.

If Floci stops before `destroy`, Terraform still remembers resources that are gone. In this step only, the fix is to delete `infra/terraform.tfstate` and `infra/terraform.tfstate.backup`. Never do that on real AWS: the resources would keep running and keep costing money.

## What this does not prove
Floci stores these settings but does not test them by default. Check them again on real AWS in step 3c:

- The firewall only lets port 80 in
- The IAM role allows enough, and not too much
- The server connects to SSM
- The server can pull an image from ECR

## Out of scope
Real AWS, pushing an image, installing Docker on the server, running the API or Nginx on it, the GitHub login role (step 4), HTTPS, and storing the state file online.

Before step 3c:
- Check the `t3.micro` price and the free plan rules again
- Decide whether to turn off T3 "unlimited" mode, which can add a charge when the server stays busy
- Decide whether to set `http_put_response_hop_limit = 1`, so that a container on the server cannot read the server's AWS credentials

## Sources
- Floci 2.8.0: [EC2](https://github.com/floci-io/floci/blob/2.8.0/docs/services/ec2.md), [ECR](https://github.com/floci-io/floci/blob/2.8.0/docs/services/ecr.md), [IAM](https://github.com/floci-io/floci/blob/2.8.0/docs/services/iam.md), [SSM](https://github.com/floci-io/floci/blob/2.8.0/docs/services/ssm.md), [Docker settings](https://github.com/floci-io/floci/blob/2.8.0/docs/configuration/docker.md), [Terraform](https://floci.io/floci/getting-started/terraform/)
- AWS: [Amazon Linux 2023 image names](https://docs.aws.amazon.com/linux/al2023/ug/ec2.html), [ECR actions](https://docs.aws.amazon.com/service-authorization/latest/reference/list_amazonelasticcontainerregistry.html), [SSM permissions](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-getting-started-instance-profile.html), [free plan server types](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-free-tier-usage.html)
