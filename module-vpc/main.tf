module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name            = "dme-module-vpc"
  cidr            = var.vpc_cidr
  azs             = var.azs
  public_subnets  = local.public_subnets
  private_subnets = local.private_subnets

  create_igw              = true
  enable_dns_support      = true
  enable_dns_hostnames    = true
  map_public_ip_on_launch = false

  enable_nat_gateway     = var.enable_nat_gateway
  single_nat_gateway     = false
  one_nat_gateway_per_az = true

  manage_default_route_table    = false
  manage_default_security_group = false
  manage_default_network_acl    = false

  tags = {
    Project     = "devops-made-easy"
    Environment = "lab"
    Terraform   = "true"
  }
}
