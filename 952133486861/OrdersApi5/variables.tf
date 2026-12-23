variable "aws_region" {
  description = "Region of every resource"
  type        = string
  default     = "us-west-2"
}

variable "name_prefix" {
  description = "Prefix of every name"
  type        = string
  default     = "s8a1"
}

variable "environment" {
  description = "Environment, also the suffix of the names"
  type        = string
  default     = "dev"
}

variable "artifacts_bucket" {
  description = "Bucket the build pipeline uploads the packages to"
  type        = string
}

variable "release" {
  description = "Release of the packages"
  type        = string
  default     = "2026-12-01"
}

variable "log_retention_days" {
  description = "How long the logs are kept"
  type        = number
  default     = 30
}

variable "runtime" {
  description = "Runtime of every function"
  type        = string
  default     = "python3.12"
}

variable "alarms_enabled" {
  description = "Whether the alarm of the dead letter queue exists"
  type        = bool
  default     = true
}
