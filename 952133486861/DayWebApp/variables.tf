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
  default     = { min = 1, max = 3, desired = 2 }
}

variable "readers" {
  description = "Reader instances of the database, by name."
  type        = map(object({ class = string, tier = number }))
  default = {
    reports = { class = "db.t4g.medium", tier = 10 }
  }
}
