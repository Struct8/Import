# The address of each resource in the state file, and the one it has in this code. Without
# these blocks, Terraform destroys the resource and creates another in its place.

moved {
  from = aws_dynamodb_table.takeover-lab-orders
  to   = aws_dynamodb_table.orders
}

moved {
  from = aws_iam_policy.takeover-lab-worker
  to   = aws_iam_policy.worker
}

moved {
  from = aws_iam_role_policy_attachment.takeover-lab-worker_attach_takeover-lab-worker
  to   = aws_iam_role_policy_attachment.worker
}

moved {
  from = aws_lambda_function.takeover-lab-worker
  to   = aws_lambda_function.worker
}

moved {
  from = aws_security_group.takeover-lab-clients
  to   = aws_security_group.clients
}

moved {
  from = aws_sns_topic.events_2
  to   = aws_sns_topic.events
}

moved {
  from = aws_sqs_queue.queue_invoices_dead
  to   = module.queue["invoices"].aws_sqs_queue.dead
}

moved {
  from = aws_sqs_queue.queue_invoices_this_2
  to   = module.queue["invoices"].aws_sqs_queue.this
}

moved {
  from = aws_sqs_queue.queue_orders_dead
  to   = module.queue["orders"].aws_sqs_queue.dead
}

moved {
  from = aws_sqs_queue.queue_orders_this_2
  to   = module.queue["orders"].aws_sqs_queue.this
}

moved {
  from = aws_sqs_queue_policy.aws_sqs_queue_policy_queue_orders_this_2_st_TakeoverLab
  to   = aws_sqs_queue_policy.orders
}

moved {
  from = aws_vpc.main_2
  to   = aws_vpc.main
}
