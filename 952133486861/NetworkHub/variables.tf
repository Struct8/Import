variable "zones" {
  description = "How many Availability Zones each network uses."
  type        = number
  default     = 3
}

variable "networks" {
  description = "The networks, with the tiers of each."
  type = map(object({
    cidr     = string
    tiers    = map(object({ index = number, public = optional(bool, false) }))
    endpoint = optional(list(string), [])
  }))
  default = {
    shared = {
      cidr     = "10.70.0.0/16"
      tiers    = { public = { index = 0, public = true }, tools = { index = 1 } }
      endpoint = ["s3", "dynamodb"]
    }
    orders = {
      cidr     = "10.71.0.0/16"
      tiers    = { app = { index = 0 }, data = { index = 1 } }
      endpoint = ["s3"]
    }
    reports = {
      cidr  = "10.72.0.0/16"
      tiers = { app = { index = 0 } }
    }
  }
}
