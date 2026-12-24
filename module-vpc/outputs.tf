output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "azs" {
  description = "Availability Zones used"
  value       = module.vpc.azs
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnets
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnets
}

output "public_subnet_cidrs" {
  description = "CIDR blocks of the public subnets"
  value       = module.vpc.public_subnets_cidr_blocks
}

output "private_subnet_cidrs" {
  description = "CIDR blocks of the private subnets"
  value       = module.vpc.private_subnets_cidr_blocks
}

output "nat_public_ips" {
  description = "Elastic IPs assigned to the NAT Gateways"
  value       = module.vpc.nat_public_ips
}
