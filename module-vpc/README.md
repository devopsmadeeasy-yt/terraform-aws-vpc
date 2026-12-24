# EP05 – Production-style VPC, public/private subnets and NAT

One VPC across three regional AZs, three public and three private subnets, and one zonal NAT gateway and Elastic IP per AZ. Uses the public [VPC module v6.9.0](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws/6.9.0). This is an isolated tutorial example, not a complete production network.

**Billable resources:** three NAT gateways and three public IPv4 addresses by default. Review the cost section before applying. Do not deploy in a shared or production account for a lab. No live AWS deployment was performed for this walkthrough.

## Files
- `variables.tf`: region, VPC CIDR and environment; defaults to `dev`, creating `dev-vpc` with `Environment = dev` (use `test` if preferred).
- `main.tf`: provider, regional AZ discovery, dynamically generated subnet CIDRs, public registry module and NAT settings.
- `outputs.tf`: VPC, AZs, subnet IDs/CIDRs and NAT Elastic IPs.

| Tier | AZ 1 | AZ 2 | AZ 3 |
|---|---|---|---|
| Public | 10.0.0.0/24 | 10.0.1.0/24 | 10.0.2.0/24 |
| Private | 10.0.3.0/24 | 10.0.4.0/24 | 10.0.5.0/24 |

`cidrsubnet(var.vpc_cidr, 8, k)` uses eight additional network bits: /16 becomes /24. Private subnets use indexes k+3; the CIDRs do not overlap. Select a canonical IPv4 /16 that does not overlap existing or planned networks. This example discovers the first three regional available AZs; it requires at least three. Before using this pattern for persistent environments, pin the verified AZ list and ordering in versioned configuration; changes to ordering or CIDRs can replace subnets. Public subnets route to an internet gateway; private default routes use their own AZ's NAT. A public route does not automatically make resources reachable (public IP and security rules also matter).

## Cost
At example AWS rates of $0.045 per zonal NAT-hour and $0.005 per public IPv4-hour, one gateway plus IP costs $0.05/hour ($36.50 per 730-hour month); three cost $0.15/hour ($109.50/month), plus $0.045/GB processed at the illustrative rate and applicable transfer. Check current pricing for your region at https://aws.amazon.com/vpc/pricing/. A single shared **zonal** NAT is cheaper at low volume but egress from all AZs depends on its AZ and other AZs may incur cross-AZ charges. Three local NATs isolate zonal egress failures and avoid NAT-related inter-AZ trips. Regional NAT Gateway is a separate AWS architecture; not the single zonal NAT flag shown here. For a disposable lab with no private internet egress requirement set `enable_nat_gateway = false` in the module block **before** applying. S3/DynamoDB gateway endpoints may reduce NAT traffic for those services. No workload is included.

## Run (disposable lab only)
Install tools/authenticate as covered in EP00 and EP01. Confirm AWS identity and lab account. For this self-contained example use a fresh local state; for production use a separately configured encrypted S3 backend with native state locking (EP02), never the old stack's state. Keep configuration, account, region and state consistent for every operation.

```bash
git clone https://github.com/devopsmadeeasy-yt/terraform-aws-vpc.git
cd terraform-aws-vpc/module-vpc
export AWS_PROFILE=dev
aws sts get-caller-identity
terraform init
terraform fmt -check
terraform validate
terraform plan -var="environment=dev" -out=vpc.tfplan
# Review all changes, including cost. Apply only if you accept charges:
terraform apply vpc.tfplan
terraform output
```

Expected outputs are the three AZs, three public and private subnet IDs/CIDRs, and three NAT IPs if enabled. Never commit state, credentials or saved plans. CI uses a mocked AWS provider for plan checks, not a live AWS apply.

## Verify and clean up
Inspect outputs, confirm routes in AWS, then run a second plan with the same variables. If retiring the disposable lab, verify the account, state and dependencies, then review `terraform plan -destroy -var="environment=dev"` and use `terraform destroy -var="environment=dev"` only for that isolated stack. Verify NAT gateways and EIPs are removed. The `environment` tag does not control account selection.

References: [AWS NAT gateway basics](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-basics.html), [AWS VPC pricing](https://aws.amazon.com/vpc/pricing/), [cidrsubnet](https://developer.hashicorp.com/terraform/language/functions/cidrsubnet). Follow [@DevOpsMadeEz](https://x.com/DevOpsMadeEz).
