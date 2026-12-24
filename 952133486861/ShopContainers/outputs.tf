output "url" {
  description = "Address of the shop."
  value       = "http://${aws_lb.main.dns_name}"
}

output "repositories" {
  value = { for name, repo in aws_ecr_repository.service : name => repo.repository_url }
}
