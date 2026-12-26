moved {
  from = aws_sns_topic.audit[0]
  to   = aws_sns_topic.audit
}

moved {
  from = aws_sqs_queue_policy.orders
  to   = aws_sqs_queue_policy.aws_sqs_queue_policy_queue_orders_this_2_st_TakeoverLab
}

moved {
  from = aws_sns_topic.events
  to   = aws_sns_topic.events_2
}

moved {
  from = aws_vpc.main
  to   = aws_vpc.main_2
}

moved {
  from = module.queue["invoices"].aws_sqs_queue.dead
  to   = aws_sqs_queue.queue_invoices_dead
}

moved {
  from = module.queue["invoices"].aws_sqs_queue.this
  to   = aws_sqs_queue.queue_invoices_this_2
}

moved {
  from = module.queue["orders"].aws_sqs_queue.dead
  to   = aws_sqs_queue.queue_orders_dead
}

moved {
  from = module.queue["orders"].aws_sqs_queue.this
  to   = aws_sqs_queue.queue_orders_this_2
}

moved {
  from = aws_security_group.clients
  to   = aws_security_group.takeover-lab-clients
}

moved {
  from = aws_dynamodb_table.orders
  to   = aws_dynamodb_table.takeover-lab-orders
}

moved {
  from = aws_lambda_function.worker
  to   = aws_lambda_function.takeover-lab-worker
}

moved {
  from = aws_iam_policy.worker
  to   = aws_iam_policy.takeover-lab-worker
}

moved {
  from = aws_iam_role_policy_attachment.worker
  to   = aws_iam_role_policy_attachment.takeover-lab-worker_attach_takeover-lab-worker
}

moved {
  from = aws_iam_role.takeover-lab-worker_1
  to   = aws_iam_role.worker
}
