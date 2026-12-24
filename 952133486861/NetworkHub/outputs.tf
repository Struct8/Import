output "networks" {
  value = { for key, network in module.network : key => network.id }
}
