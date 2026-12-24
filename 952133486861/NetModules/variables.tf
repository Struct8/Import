variable "project_name" {
  description = "Prefix of every resource name."
  type        = string
  default     = "s8imp"
}

variable "environment" {
  description = "Environment name, part of every resource name."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS Region of the network."
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.50.0.0/16"
}
