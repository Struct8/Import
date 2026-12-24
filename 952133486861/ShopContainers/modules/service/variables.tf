variable "region" { type = string }
variable "name" { type = string }
variable "image" { type = string }
variable "repository_name" { type = string }
variable "cpu" { type = number }
variable "memory" { type = number }
variable "desired_count" { type = number }
variable "command" { type = list(string) }
variable "cluster_arn" { type = string }
variable "cluster_name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "listener_arn" { type = string }
variable "alb_security_group_id" { type = string }
variable "log_retention_days" { type = number }

variable "environment" {
  type    = map(string)
  default = {}
}

variable "route" {
  description = "How the load balancer reaches the service. Null for a service with no HTTP."
  type = object({
    port     = number
    path     = string
    priority = number
  })
  default = null
}

variable "scaling" {
  description = "Limits of the number of tasks. Null keeps desired_count."
  type = object({
    min        = number
    max        = number
    cpu_target = number
  })
  default = null
}
