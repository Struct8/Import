variable "name" { type = string }
variable "cidr" { type = string }
variable "zones" { type = list(string) }
variable "endpoints" { type = list(string) }

variable "tiers" {
  type = map(object({ index = number, public = optional(bool, false) }))
}
