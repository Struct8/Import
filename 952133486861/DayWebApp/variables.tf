variable "region" {
  type    = string
  default = "us-west-2"
}

variable "project" {
  type    = string
  default = "s8a2"
}

variable "capacity" {
  description = "How many servers the application runs."
  type        = object({ min = number, max = number, desired = number })
  default     = { min = 1, max = 4, desired = 3 }
}

variable "readers" {
  description = "Reader instances of the database, by name."
  type = map(object({
    class                 = string
    tier                  = number
    apply_immediately     = optional(bool, true)
    copy_tags_to_snapshot = optional(bool)
  }))
  default = {
    reports   = { class = "db.t4g.medium", tier = 10 }
    analytics = { class = "db.r6g.large", tier = 1, apply_immediately = false, copy_tags_to_snapshot = true }
  }
}
