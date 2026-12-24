output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}

output "database_subnet_group_name" {
  value = module.vpc.database_subnet_group_name
}

output "web_security_group_id" {
  value = module.web_sg.id
}

output "app_security_group_id" {
  value = module.app_sg.id
}

output "items_table_name" {
  value = aws_dynamodb_table.items.name
}

output "reader_function_name" {
  value = aws_lambda_function.reader.function_name
}
