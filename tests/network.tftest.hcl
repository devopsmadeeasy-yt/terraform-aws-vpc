mock_provider "aws" {}

variables {
  region     = "us-west-2"
  account_id = "123456789012"
  azs        = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

run "network_layout" {
  command = plan

  assert {
    condition     = aws_vpc.main.cidr_block == "10.42.0.0/16" && aws_vpc.main.enable_dns_support && aws_vpc.main.enable_dns_hostnames
    error_message = "VPC CIDR or DNS settings are incorrect."
  }

  assert {
    condition     = [aws_subnet.public_a.cidr_block, aws_subnet.public_b.cidr_block, aws_subnet.public_c.cidr_block, aws_subnet.private_a.cidr_block, aws_subnet.private_b.cidr_block, aws_subnet.private_c.cidr_block] == ["10.42.1.0/24", "10.42.2.0/24", "10.42.3.0/24", "10.42.11.0/24", "10.42.12.0/24", "10.42.13.0/24"]
    error_message = "Subnet CIDRs do not match the tutorial."
  }

  assert {
    condition     = tolist([aws_subnet.public_a.availability_zone, aws_subnet.public_b.availability_zone, aws_subnet.public_c.availability_zone]) == var.azs && tolist([aws_subnet.private_a.availability_zone, aws_subnet.private_b.availability_zone, aws_subnet.private_c.availability_zone]) == var.azs
    error_message = "Public and isolated private subnets must be paired across three AZs."
  }

  assert {
    condition     = !aws_subnet.public_a.map_public_ip_on_launch && !aws_subnet.public_b.map_public_ip_on_launch && !aws_subnet.public_c.map_public_ip_on_launch && !aws_subnet.private_a.map_public_ip_on_launch && !aws_subnet.private_b.map_public_ip_on_launch && !aws_subnet.private_c.map_public_ip_on_launch
    error_message = "Automatic public IPv4 assignment must remain disabled."
  }
}

run "reject_duplicate_azs" {
  command = plan

  variables {
    azs = ["us-west-2a", "us-west-2a", "us-west-2c"]
  }

  expect_failures = [var.azs]
}
