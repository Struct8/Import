variable "region" {
  type    = string
  default = "us-west-2"
}

variable "queues" {
  description = "One work queue, with its dead-letter queue, per kind of message."
  type        = map(object({ visibility = number, attempts = number }))
  default = {
    orders   = { visibility = 60, attempts = 3 }
    invoices = { visibility = 90, attempts = 5 }
  }
}

variable "keep_audit_topic" {
  type    = bool
  default = false
}
