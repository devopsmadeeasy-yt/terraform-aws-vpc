variable "region" {
  description = "AWS region for the VPC."
  type        = string
}

variable "account_id" {
  description = "Expected AWS account ID; verify before applying."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Supply a 12-digit AWS account ID."
  }
}

variable "azs" {
  description = "Two distinct regional Availability Zone names, pinned for this VPC."
  type        = list(string)

  validation {
    condition     = length(var.azs) == 2 && length(distinct(var.azs)) == 2
    error_message = "Supply exactly two distinct Availability Zone names."
  }
}
