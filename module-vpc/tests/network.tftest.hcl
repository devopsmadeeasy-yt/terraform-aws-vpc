mock_provider "aws" {}

variables {
  region     = "us-west-2"
  account_id = "123456789012"
  azs        = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

run "no_nat_by_default" {
  command = plan

  assert {
    condition     = tolist(local.public_subnets) == tolist(["10.42.1.0/24", "10.42.2.0/24", "10.42.3.0/24"])
    error_message = "Public CIDRs must be unique and ordered."
  }

  assert {
    condition     = tolist(local.private_subnets) == tolist(["10.42.11.0/24", "10.42.12.0/24", "10.42.13.0/24"])
    error_message = "Private CIDRs must be unique and ordered."
  }

  assert {
    condition     = length(module.vpc.public_subnets) == 3 && length(module.vpc.private_subnets) == 3
    error_message = "Create three public and three private subnets."
  }

  assert {
    condition     = length(module.vpc.natgw_ids) == 0
    error_message = "The default must not provision NAT gateways."
  }
}

run "one_nat_per_az" {
  command = plan

  variables {
    enable_nat_gateway = true
  }

  assert {
    condition     = length(module.vpc.natgw_ids) == 3
    error_message = "Opt-in must plan one NAT gateway per AZ."
  }

  assert {
    condition     = length(module.vpc.private_route_table_ids) == 3
    error_message = "Use an AZ-local private route table for each tier."
  }
}
