variable "name" {
  description = "Name of the work queue. The dead-letter queue takes the same name with -dlq."
  type        = string
}

variable "visibility_timeout_seconds" {
  description = "Seconds a received message stays hidden from other consumers."
  type        = number
}

variable "max_receive_count" {
  description = "Receives of a message before it moves to the dead-letter queue."
  type        = number
}
