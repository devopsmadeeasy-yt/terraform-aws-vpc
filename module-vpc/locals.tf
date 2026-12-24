locals {
  public_subnets = [
    for i, az in var.azs :
    cidrsubnet(var.vpc_cidr, 8, i + 1)
  ]

  private_subnets = [
    for i, az in var.azs :
    cidrsubnet(var.vpc_cidr, 8, i + 11)
  ]
}
