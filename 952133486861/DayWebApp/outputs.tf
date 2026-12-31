output "address" {
  value = "http://${module.alb.dns_name}"
}

output "database" {
  value = module.database.cluster_endpoint
}
