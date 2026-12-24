variable "region" {
  description = "Region where the shop runs."
  type        = string
  default     = "us-west-2"
}

variable "name" {
  description = "Prefix of the names of every resource."
  type        = string
  default     = "s8a3"
}

variable "vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}

variable "image" {
  description = "Public image every service runs until the first build reaches ECR."
  type        = string
  default     = "public.ecr.aws/docker/library/python:3.12-alpine"
}

variable "log_retention_days" {
  description = "How long the logs of every service are kept."
  type        = number
  default     = 14
}

variable "refunds" {
  description = "Whether the API accepts refunds."
  type        = bool
  default     = true
}
