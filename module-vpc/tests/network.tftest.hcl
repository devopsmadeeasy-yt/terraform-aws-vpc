mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
    }
  }
}

run "three_az_network" {
  command = plan

  assert {
    condition     = var.environment == "dev"
    error_message = "The tutorial environment must default to dev."
  }

  assert {
    condition     = tolist(local.azs) == tolist(["us-west-2a", "us-west-2b", "us-west-2c"])
    error_message = "Select the first three available regional AZs."
  }

  assert {
    condition     = tolist(local.public_subnets) == tolist(["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"])
    error_message = "Public subnet CIDRs must be correct."
  }

  assert {
    condition     = tolist(local.private_subnets) == tolist(["10.0.3.0/24", "10.0.4.0/24", "10.0.5.0/24"])
    error_message = "Private subnet CIDRs must be correct."
  }

  assert {
    condition     = length(module.vpc.public_subnets) == 3 && length(module.vpc.private_subnets) == 3
    error_message = "Create six subnets."
  }

  assert {
    condition     = length(module.vpc.natgw_ids) == 3 && length(module.vpc.private_route_table_ids) == 3
    error_message = "Plan a zonal NAT and private route table per AZ."
  }
}
