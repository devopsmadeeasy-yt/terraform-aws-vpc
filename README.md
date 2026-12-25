# DevOps Made Easy | Terraform on AWS - EP05: VPC & Networking

**Current video companion:** [module-vpc/](module-vpc/) — three AZs, three public and three private subnets using the public Terraform module and `cidrsubnet`. Follow the README in that directory. It provisions paid NAT resources by default; review pricing before applying.

The original two-AZ explicit-resource example below is retained as a separate legacy root; do not reuse its state for the module example.

**Real DevOps. Real Solutions. Real Fast.**

Build a reusable IPv4-only AWS network foundation spanning three regional Availability Zones: three public and three **isolated private** subnets, explicit route table associations, and an internet gateway. No NAT gateway, instances, Elastic IPs, or workloads are provisioned.

[EP00 - Tool Setup](https://github.com/devopsmadeeasy-yt/terraform-aws-setup) · [EP01 - Authentication](https://github.com/devopsmadeeasy-yt/terraform-aws-auth) · [EP02 - S3 Remote State](https://github.com/devopsmadeeasy-yt/terraform-aws-state) · [Follow us on X](https://x.com/DevOpsMadeEz)

## Network design

| Tier | AZ A | AZ B | AZ C |
|---|---|---|---|
| Public | 10.42.1.0/24 | 10.42.2.0/24 | 10.42.3.0/24 |
| Isolated private | 10.42.11.0/24 | 10.42.12.0/24 | 10.42.13.0/24 |

VPC: `10.42.0.0/16`. The public table directs IPv4 default traffic (`0.0.0.0/0`) to the internet gateway; the isolated private table retains only the AWS-created VPC-local route. All subnets explicitly disable automatic public IPv4 assignment. A public subnet is defined by its route, not by whether it assigns public IPs.

This is a learning foundation, not a complete production network. Workloads will need appropriate security groups and, where required, controlled public IPv4, a NAT gateway, VPC endpoints or another egress design. No workload or traffic isolation policy is demonstrated here; the VPC local route permits routing between subnets, subject to security controls. For real environments, choose a nonoverlapping address plan based on existing and future networks.

## 1. Prerequisites and account verification

Use macOS or Linux, Git, AWS CLI v2, Terraform 1.10+, an authorized AWS profile, and the private versioned S3 bucket created in EP02. The AWS identity must have narrowly scoped permission to describe AZs, create/read/tag/delete the VPC components in this example, and access the new S3 state key/lock. Do not use a production/shared account unless explicitly authorized. Review AWS pricing; this stack creates no NAT gateways, public IPv4 allocations or compute resources, but backend storage/API requests and future resources can incur charges.

```bash
cd ~
ORG=https://github.com/devopsmadeeasy-yt
git clone "$ORG/terraform-aws-vpc.git"
cd ~/terraform-aws-vpc

export AWS_PROFILE=dev
aws sts get-caller-identity
```

Confirm the returned account is the intended lab account. For expired SSO credentials, run `aws sso login --profile "$AWS_PROFILE"`. If credential environment variables point to an unexpected identity, use a clean shell or clear the conflicting credential variables before selecting the profile again.

```bash
ACCOUNT_ID=$(aws sts get-caller-identity \
  --query Account --output text)
BUCKET="devops-made-easy-tfstate-${ACCOUNT_ID}"
REGION="us-west-2"
KEY="ep05-vpc/terraform.tfstate"

export TF_VAR_account_id="$ACCOUNT_ID"
export TF_VAR_region="$REGION"
```

Use the exact EP02 bucket name and its region; change the prefix/suffix if you customized it. Keep the same values in this shell. The example places the VPC in the same region as its state bucket for simplicity. The new stack has independent state and lock objects.

```bash
aws s3api get-bucket-versioning \
  --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$ACCOUNT_ID"

aws s3api list-object-versions \
  --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$ACCOUNT_ID" \
  --prefix "$KEY"
```

For a **new deployment**, confirm Status is Enabled and the prefix contains no versions, delete markers or lockfile history. Stop on any error or unexpected state. If reusing a verified existing deployment of this exact configuration, use its original state key and preserve its AZ inputs rather than selecting a new key or overwriting a different stack's state. If versioning was just enabled, wait until the EP02 recommended propagation interval has elapsed.

```bash
aws ec2 describe-availability-zones \
  --region "$REGION" \
  --filters Name=zone-type,Values=availability-zone \
            Name=state,Values=available \
  --query 'AvailabilityZones[].ZoneName' \
  --output table

export TF_VAR_azs='["us-west-2a","us-west-2b","us-west-2c"]'
```

Choose exactly three distinct, available regional AZ names returned by your account. Change the example values to match. The ordered list determines each subnet's AZ; **pin these values for the lifetime of the stack**. Changing a subnet's AZ can require replacement. Persist the verified inputs in your approved private deployment configuration or CI variables for subsequent runs rather than depending on ephemeral shell variables. Do not commit credentials or Terraform state.

The provider checks `allowed_account_ids` against the expected account; the backend is checked separately with `--expected-bucket-owner`. Confirm the account ID before exporting the input; do not treat an ID derived from the current credentials as verification by itself.

## 2. Understand the Terraform configuration

- [versions.tf](versions.tf): Terraform version, AWS provider 6.x constraint, encrypted S3 backend with native locking.
- [providers.tf](providers.tf): AWS region, account guard and shared project tag.
- [variables.tf](variables.tf): typed region/account/AZ inputs, including validation for three distinct AZs.
- [vpc.tf](vpc.tf): VPC, DNS support and internet gateway.
- [subnets.tf](subnets.tf): six nonoverlapping CIDRs and AZ assignments.
- [routing.tf](routing.tf): two route tables, public default route, explicit association of all six subnets.
- [outputs.tf](outputs.tf): VPC, public/private subnet and route table IDs for later tutorials.

The resource definitions are intentionally explicit so you can follow every dependency. Reusable modules and iteration are covered in the separate [Terraform Fundamentals — Public & Private Modules](https://github.com/devopsmadeeasy-yt/terraform-fundamentals-modules) tutorial.

### Public VPC modules vs. explicit resources

A reviewed public VPC module can reduce repetitive HCL and provide well-tested patterns. Pin a reviewed release, review source and transitive dependencies, check defaults (particularly NAT gateways, endpoints and subnet sizes), and inspect the plan. A private wrapper can enforce organizational naming, tags and approved network patterns. Explicit resources make the network relationships and cost-producing components easy to inspect in this lab. Avoid blind module upgrades; inspect replacement plans and state addresses before changing an existing stack.

If you already deployed the earlier two-AZ draft, keep the first two AZs in their original order and append a verified third AZ. The resource addresses for A and B are unchanged; review the plan before applying. Do not change existing AZ assignments or apply if unrelated changes appear.

## 3. Initialize and deploy

```bash
terraform init \
  -backend-config="bucket=$BUCKET" \
  -backend-config="region=$REGION" \
  -backend-config="key=$KEY"

terraform workspace show
terraform plan
```

Confirm workspace `default`. On an unused state the plan should contain **16 to add, 0 to change, 0 to destroy**: one VPC, six subnets, one internet gateway, two route tables, and six associations. AWS also creates default VPC components such as the main route table, default security group and network ACL automatically; they are not separate managed resources in this plan.

```bash
terraform apply

# Expected on a fresh lab:
# Apply complete! Resources: 16 added,
# 0 changed, 0 destroyed.

terraform output
```

Only approve the interactive apply after confirming that the plan contains the intended lab resources. Do not use auto-approval. The comments are illustrative, not captured live AWS output. Keep the generated provider lockfile with your deployment configuration; do not commit state or saved plans.

## 4. Verify the deployment

```bash
VPC_ID=$(terraform output -raw vpc_id)
FIELDS='[AvailabilityZone,CidrBlock,MapPublicIpOnLaunch]'
aws ec2 describe-subnets \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query "Subnets[].$FIELDS" \
  --output table
```

Verify six subnets, three distinct AZs, the six CIDRs above and disabled automatic public IPv4 assignment.

```bash
FIELDS='{ID:RouteTableId,Routes:Routes}'
aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query "RouteTables[].$FIELDS" --output json

terraform plan
# No changes.
```

Inspect the table identified by `terraform output -raw public_route_table_id` and the table identified by `terraform output -raw private_route_table_id`. Both should have the local VPC route. The public table additionally has the IPv4 default route to the internet gateway. The isolated private table has no such route. AWS's automatically created main route table also appears in the listing.

For explicit association verification:

```bash
aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query 'RouteTables[].{ID:RouteTableId,Subnets:Associations[].SubnetId}' \
  --output json
```

Match each managed table's subnet IDs to the corresponding `terraform output` lists. A second plan should have no changes if the configuration and actual AWS resources match.

## 5. Keep the network or retire the disposable lab

The next AWS episode will build on the network. The output values are identifiers, not credentials. Keep the VPC and its backend state if you plan to follow along.

If retiring **only this disposable stack**, first confirm no ECS, EKS, RDS, or other external stacks or resources depend on the VPC. Restore the original verified profile, region, AZ and backend settings. Review:

```bash
terraform plan -destroy
```

Only after confirming it targets exactly the intended disposable network, run `terraform destroy` and review its interactive plan. Never destroy a shared or dependency-bearing VPC. The state bucket and its version history are managed separately.

## Validation

The GitHub Actions workflow checks Terraform formatting and configuration and runs a mocked AWS-provider test for the VPC CIDR, DNS, subnet CIDRs, AZ pairing and public IP settings. No live AWS credentials are used by CI. A successful mocked test is not proof that an AWS deployment succeeded.

References: [AWS subnet types](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html) · [Internet gateway routing](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html) · [Terraform S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3).
