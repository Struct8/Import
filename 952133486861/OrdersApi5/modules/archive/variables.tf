variable "prefix" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "runtime" {
  type = string
}

variable "log_retention_days" {
  type = number
}

variable "table_name" {
  type = string
}

variable "table_arn" {
  type = string
}

variable "package" {
  type = object({ bucket = string, key = string })
}
