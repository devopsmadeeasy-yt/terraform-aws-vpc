# DME EP05 — Three-AZ VPC with a public Terraform module

One VPC, three AZs, three public and three private subnets. Use the pinned [terraform-aws-modules/vpc/aws 6.9.0](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws/6.9.0) module and generate the subnet CIDRs from one IPv4 /16 with [cidrsubnet](https://developer.hashicorp.com/terraform/language/functions/cidrsubnet).

**New disposable lab stack only.** This example is a separate Terraform root from the older explicit-resource example. Never point it at that stack's state; migrating existing resources is outside EP05.

| Tier | First AZ | Second AZ | Third AZ |
|---|---|---|---|
| Public | 10.42.1.0/24 | 10.42.2.0/24 | 10.42.3.0/24 |
| Private | 10.42.11.0/24 | 10.42.12.0/24 | 10.42.13.0/24 |

`cidrsubnet(prefix, newbits, netnum)`: adding 8 bits to a /16 creates /24s. The indexes 1–3 and 11–13 reserve separate ranges. Choose a nonoverlapping /16; preserve the CIDR plan and AZ order after deployment. Each public subnet has a route to the internet gateway, but automatic public IPv4 assignment is disabled. Private subnets have no direct IGW route. With NAT disabled, private subnets lack default internet egress; the VPC local route remains, subject to security controls.

## Setup and deployment

Install tools and configure AWS authentication as in EP00–EP02. Use macOS or Linux, Terraform >= 1.10, authorized lab credentials, and an existing private, versioned S3 backend bucket. Verify the account independently before proceeding.

```bash
git clone https://github.com/devopsmadeeasy-yt/terraform-aws-vpc.git
cd terraform-aws-vpc/module-vpc
export AWS_PROFILE=dev
aws sts get-caller-identity
export TF_VAR_account_id="YOUR_VERIFIED_12_DIGIT_ACCOUNT_ID"
export TF_VAR_region=us-west-2
aws ec2 describe-availability-zones \
  --region "$TF_VAR_region" \
  --filters Name=zone-type,Values=availability-zone Name=state,Values=available \
  --query 'AvailabilityZones[].ZoneName' --output table
```

Select three distinct available regional AZ names; the values below are an example. Keep them, the VPC CIDR and backend key fixed for the deployed stack.

```bash
export TF_VAR_azs='["us-west-2a","us-west-2b","us-west-2c"]'
BUCKET="devops-made-easy-tfstate-${TF_VAR_account_id}"
REGION="$TF_VAR_region"
KEY="ep05-module-vpc/terraform.tfstate"
aws s3api get-bucket-versioning --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$TF_VAR_account_id"
aws s3api list-object-versions --bucket "$BUCKET" --region "$REGION" \
  --expected-bucket-owner "$TF_VAR_account_id" --prefix "$KEY"
```

Confirm the bucket name/region match EP02, versioning is enabled and this **new** key has no previous state or lock history. Stop at any error or unexpected state. Reuse the same key for this stack on later runs.

```bash
terraform init -backend-config="bucket=$BUCKET" \
  -backend-config="region=$REGION" \
  -backend-config="key=$KEY"
terraform fmt -check
terraform validate
terraform workspace show
terraform plan -out=vpc.tfplan
# Confirm default workspace and review all changes.
terraform apply vpc.tfplan
terraform output
terraform plan
```

Expected: three public and three private subnets; no NAT gateway by default; second plan is no changes when configuration and AWS match. The walkthrough is a code/expected-result demonstration, not a claim that an AWS deployment was performed. Do not commit saved plans or state; keep the provider lockfile.

## NAT choices and costs

The walkthrough uses **zonal** public NAT gateways. One shared zonal NAT reduces fixed hourly charges but depends on that one AZ and may incur extra cross-AZ data transfer for other AZs. For resilient zonal egress, select one per AZ and route each private subnet to its local NAT. This increases fixed hourly and public IPv4 costs. Public subnets already use the IGW. AWS also offers a [Regional NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateways-regional.html) with automatic AZ expansion; it is a different design from one shared zonal NAT, not demonstrated by this module example.

Illustrative 730-hour month at $0.045 per zonal NAT-hour and $0.005 per public IPv4-hour (one address per NAT): one zonal NAT ≈ $36.50/month, three ≈ $109.50/month, before data processing, cross-AZ and internet transfer charges. Rates vary by region; check [AWS VPC pricing](https://aws.amazon.com/vpc/pricing/). No NAT resources or Elastic IPs are created by default. Gateway endpoints for S3/DynamoDB can avoid NAT for those supported services. Backend storage/API calls and other resources may still incur charges.

If you explicitly need and accept the cost of three NAT gateways, set `TF_VAR_enable_nat_gateway=true`, persist that choice in deployment configuration, and make a new reviewed plan. Do not apply until you accept the ongoing expense. See [AWS NAT gateway basics](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-basics.html).

## Verify and clean up

```bash
terraform output subnet_plan
VPC_ID=$(terraform output -raw vpc_id)
aws ec2 describe-route-tables --region "$TF_VAR_region" \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query 'RouteTables[].{ID:RouteTableId,Routes:Routes,Subnets:Associations[].SubnetId}'
```

Check the public and private route table IDs from outputs: public default route to IGW; private default route to same-AZ NAT only when enabled. No workloads are provisioned. Keep the stack if needed for ECS/EKS tutorials. Before retiring a disposable lab, restore verified account, AZs, CIDR, backend and NAT input values; ensure no dependencies; review `terraform plan -destroy` and confirm `terraform destroy` targets only this stack. Never destroy shared infrastructure.

Source: [official module](https://github.com/terraform-aws-modules/terraform-aws-vpc/tree/v6.9.0). [Follow DME on X](https://x.com/DevOpsMadeEz).
