variable "region" {
  type        = string
  description = "AWS region (match the intended deployment)."
}

variable "account_id" {
  type        = string
  description = "Expected lab account ID, independently verified."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Supply an expected 12-digit AWS account ID."
  }
}

variable "azs" {
  type        = list(string)
  description = "Three distinct available regional AZs, in fixed order."

  validation {
    condition     = length(var.azs) == 3 && length(distinct(var.azs)) == 3
    error_message = "Supply exactly three distinct AZ names."
  }
}

variable "vpc_cidr" {
  type        = string
  default     = "10.42.0.0/16"
  description = "Nonoverlapping canonical IPv4 /16 for this lab VPC."

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && can(regex("/16$", var.vpc_cidr)) && try(cidrsubnet(var.vpc_cidr, 0, 0) == var.vpc_cidr, false)
    error_message = "Supply a canonical IPv4 /16 CIDR."
  }
}

variable "enable_nat_gateway" {
  type        = bool
  default     = false
  description = "Opt in to three billable zonal public NAT gateways."
}
