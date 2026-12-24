variable "region" {
  description = "Region where the pipeline runs."
  type        = string
  default     = "us-west-2"
}

variable "name" {
  description = "Prefix of the names of every resource."
  type        = string
  default     = "s8a6"
}

variable "buffer" {
  description = "How much Firehose gathers before it writes a file."
  type = object({
    size_mb  = number
    interval = number
  })
  default = { size_mb = 128, interval = 60 }
}

variable "raw_retention_days" {
  description = "How long the raw events are kept."
  type        = number
  default     = 30
}
