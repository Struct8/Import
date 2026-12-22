output "api_url" {
  description = "Address of the API"
  value       = aws_apigatewayv2_api.http.api_endpoint
}

output "table_name" {
  description = "Name of the orders table"
  value       = aws_dynamodb_table.orders.name
}

output "function_names" {
  description = "Name of each function"
  value       = { for key, f in aws_lambda_function.this : key => f.function_name }
}
