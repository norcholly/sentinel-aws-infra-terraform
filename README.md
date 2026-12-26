# sentinel-aws-infra-terraform

Modular Terraform for a small, cost-aware AWS web stack: a multi-AZ VPC, an internet-facing Application Load Balancer, one EC2 instance managed only through SSM Session Manager (no SSH), CloudWatch monitoring, and an S3 remote state backend with DynamoDB locking.

Built as a learning project. The trade-offs that keep it cheap are deliberate, and they are listed in [Design decisions and known limitations](#design-decisions-and-known-limitations).

![Architecture](docs/architecture.png)

## What it builds

| Area | Resources |
|---|---|
| **Network** (`modules/vpc`) | VPC `10.0.0.0/16` across 2 AZs · 2 public subnets routed to an Internet Gateway · 2 private subnets with local routing only (no NAT) |
| **Security** (`modules/security`) | ALB security group: HTTP 80 from the internet, egress only to the app port inside the VPC · App security group: app port **only from the ALB security group** · IAM role and instance profile with `AmazonSSMManagedInstanceCore` |
| **Compute** (`modules/compute`) | Internet-facing ALB in both public subnets · HTTP listener on 80 · target group on port 8000 with a `/health` check · one `t3.micro` Ubuntu 24.04 instance (IMDSv2 required, encrypted gp3 root volume) running an nginx container as a placeholder app |
| **Observability** (`modules/observability`) | CloudWatch log group (7-day retention) · CPU utilization alarm |
| **State** (`bootstrap/`) | S3 bucket (versioning, SSE-S3 encryption, public access blocked, `prevent_destroy`) · DynamoDB lock table (on-demand) |

Every resource gets `Project`, `Environment` and `ManagedBy = terraform` tags through the provider's `default_tags`.

## Repository layout

```
bootstrap/            # one-time: state bucket + lock table (local state)
environments/dev/     # root module: wires the modules together, S3 backend
modules/
  vpc/                # VPC, subnets (for_each), IGW, route tables
  security/           # security groups, SSM IAM role
  compute/            # ALB, target group, listener, EC2 + user_data
  observability/      # log group, CPU alarm
docs/                 # architecture diagram
```

Values flow only through the root module: e.g. `module.vpc.vpc_id` → `module.security` → `module.compute`. Modules have no defaults for network values such as `vpc_cidr`, so a missing input fails at `plan` instead of silently using a wrong value.

## Prerequisites

- Terraform `>= 1.10`, AWS provider `~> 5.0`
- AWS CLI v2 with credentials for an account you own
- [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) for shell access

## Usage

**1. Bootstrap the backend (once).** S3 bucket names are global, so change the bucket name in `bootstrap/main.tf` and in the `backend "s3"` block of `environments/dev/providers.tf` to your own.

```bash
cd bootstrap
terraform init && terraform apply
```

**2. Deploy the dev environment.**

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan        # expect: 24 to add
terraform apply
```

**3. Test it.** The instance needs a few minutes for `user_data` to install Docker and start the app.

```bash
curl "http://$(terraform output -raw alb_dns_name)/health"
# {"status":"ok","service":"sentinel"}

aws ssm start-session --target "$(terraform output -raw instance_id)"
```

**4. Tear down.** The state bucket is protected by `prevent_destroy` and is kept on purpose.

```bash
terraform destroy
```

## Cost

The dev stack costs roughly **$0.05–0.06 per hour** in `eu-central-1` while it is running: ALB hours, one `t3.micro`, and public IPv4 addresses (ALB and EC2). That is about **$1.30 per day**, so destroy it when you are done. The state bucket and the on-demand lock table cost cents per month. Check current prices in the [AWS Pricing Calculator](https://calculator.aws/).

## Security scanning

```bash
terraform fmt -check -recursive
terraform validate
trivy config --tf-vars environments/dev/terraform.tfvars.example .
```

**Result: 0 CRITICAL, 0 HIGH.** Pass `--tf-vars`: without variable values, Trivy cannot expand `for_each` resources and skips them.

The findings below are suppressed with `trivy:ignore`, each with a written justification in the code:

| Check | Why it is accepted |
|---|---|
| AWS-0053 ALB is public | Internet-facing by design: the ALB is the entry point |
| AWS-0054 HTTP listener | No custom domain or ACM certificate in the dev lab |
| AWS-0104 open egress | No NAT Gateway or VPC endpoints, so the instance reaches SSM, apt and Docker Hub directly |
| AWS-0132 no KMS CMK on S3 | SSE-S3 keeps the lab within budget |

These MEDIUM and LOW findings remain open and are accepted for a dev lab:
- VPC Flow Logs disabled
- DynamoDB point-in-time recovery disabled
- No customer-managed KMS key on DynamoDB or the log group
- S3 access logging disabled

## Design decisions and known limitations

- **No NAT Gateway (~$35/month).** The instance runs in a public subnet with a public IP so it can reach the internet for packages and SSM. It is still not reachable from the internet: its security group accepts traffic only from the ALB, and there is no SSH. The private subnets are created but unused. In production the instance would sit in a private subnet behind a NAT Gateway or VPC endpoints.
- **Not highly available.** The ALB spans two AZs, but there is a single instance and no Auto Scaling group.
- **HTTP only.** An HTTPS listener with ACM and an 80 → 443 redirect is the next step once a domain exists.
- **Monitoring is minimal.** The CPU alarm has no notification action (no SNS topic), and nothing ships application logs to the log group yet (no CloudWatch agent). CloudTrail is not part of this project.
- **State locking uses DynamoDB.** Terraform 1.11+ deprecates `dynamodb_table` in favor of S3-native locking (`use_lockfile = true`). The DynamoDB table is kept deliberately, to practice the classic pattern. Switching to `use_lockfile` is a one-line backend change.
- **The backend is tied to one account.** The bucket name is hardcoded, so a clone must change it (see Usage). A partial backend configuration (`-backend-config`) would remove that step.
- **The bootstrap uses local state.** This is the usual chicken-and-egg trade-off. Its state file is not committed.
- **The placeholder app is not pinned.** `nginx:alpine` is used without a digest.

## Roadmap

- [ ] CI workflow: `fmt`, `validate`, `trivy config` on every pull request
- [ ] `cost_guard.py`: boto3 script that reports forgotten billable resources
