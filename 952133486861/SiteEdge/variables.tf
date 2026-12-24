variable "domain" {
  type    = string
  default = "s8a5.example.com"
}

variable "blocked_countries" {
  type    = list(string)
  default = []
}
