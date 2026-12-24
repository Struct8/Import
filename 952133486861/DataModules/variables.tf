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
  description = "AWS Region of the data resources."
  type        = string
  default     = "us-west-2"
}

variable "queues" {
  description = "Work queues of the application. Each one gets its own dead-letter queue."
  type = map(object({
    visibility_timeout_seconds = number
    max_receive_count          = number
  }))
  default = {
    orders = {
      visibility_timeout_seconds = 60
      max_receive_count          = 5
    }
    emails = {
      visibility_timeout_seconds = 30
      max_receive_count          = 3
    }
  }
}
