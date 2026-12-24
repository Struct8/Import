output "url" {
  description = "Address of the shop."
  value       = "http://${aws_lb.main.dns_name}"
}

output "repositories" {
  value = { for name, service in module.service : name => service.repository_url }
}
