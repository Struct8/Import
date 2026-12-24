module "service" {
  source   = "./modules/service"
  for_each = local.services

  name          = "${var.name}-${each.key}"
  image         = var.image
  cpu           = each.value.cpu
  memory        = each.value.memory
  desired_count = each.value.desired_count
  environment   = each.value.environment
  command       = each.value.command
  route         = try(each.value.route, null)
  scaling       = try(each.value.scaling, null)

  region                = var.region
  cluster_arn           = aws_ecs_cluster.main.arn
  cluster_name          = aws_ecs_cluster.main.name
  vpc_id                = aws_vpc.main.id
  subnet_ids            = [for s in aws_subnet.public : s.id]
  listener_arn          = aws_lb_listener.http.arn
  alb_security_group_id = aws_security_group.alb.id
  log_retention_days    = var.log_retention_days
}
