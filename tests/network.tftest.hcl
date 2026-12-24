mock_provider "aws" {}

variables {
  region     = "us-west-2"
  account_id = "123456789012"
  azs        = ["us-west-2a", "us-west-2b"]
}

run "network_layout" {
  command = plan

  assert {
    condition     = aws_vpc.main.cidr_block == "10.42.0.0/16" && aws_vpc.main.enable_dns_support && aws_vpc.main.enable_dns_hostnames
    error_message = "VPC CIDR or DNS settings are incorrect."
  }

  assert {
    condition     = aws_subnet.public_a.cidr_block == "10.42.1.0/24" && aws_subnet.public_b.cidr_block == "10.42.2.0/24" && aws_subnet.private_a.cidr_block == "10.42.11.0/24" && aws_subnet.private_b.cidr_block == "10.42.12.0/24"
    error_message = "Subnet CIDRs do not match the tutorial."
  }

  assert {
    condition     = aws_subnet.public_a.availability_zone == var.azs[0] && aws_subnet.private_a.availability_zone == var.azs[0] && aws_subnet.public_b.availability_zone == var.azs[1] && aws_subnet.private_b.availability_zone == var.azs[1]
    error_message = "Public and private subnets must be paired across two AZs."
  }

  assert {
    condition     = !aws_subnet.public_a.map_public_ip_on_launch && !aws_subnet.public_b.map_public_ip_on_launch && !aws_subnet.private_a.map_public_ip_on_launch && !aws_subnet.private_b.map_public_ip_on_launch
    error_message = "Automatic public IPv4 assignment must remain disabled."
  }
}
