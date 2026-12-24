output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnets
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}

output "public_route_table_ids" {
  value = module.vpc.public_route_table_ids
}

output "private_route_table_ids" {
  value = module.vpc.private_route_table_ids
}

output "nat_gateway_ids" {
  value = module.vpc.natgw_ids
}

output "subnet_plan" {
  value = [
    for i, az in var.azs : {
      az      = az
      public  = local.public_subnets[i]
      private = local.private_subnets[i]
    }
  ]
}
