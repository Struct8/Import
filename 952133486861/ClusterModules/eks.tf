module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = local.cluster_name
  kubernetes_version = var.kubernetes_version

  endpoint_public_access       = true
  endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  # The identity that runs the apply becomes cluster admin through an access entry.
  enable_cluster_creator_admin_permissions = true

  # Creates the IAM OIDC provider that IRSA needs.
  enable_irsa = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # The API server reaches the app pods when a Service is read through its proxy
  # (kubectl get --raw .../services/app:80/proxy/). The module opens only the
  # kubelet and webhook ports to the control plane; 8080 is the container port
  # of the application.
  node_security_group_additional_rules = {
    ingress_cluster_app_http = {
      description                   = "Control plane to the app pods (Service proxy)"
      protocol                      = "tcp"
      from_port                     = 8080
      to_port                       = 8080
      type                          = "ingress"
      source_cluster_security_group = true
    }
  }

  addons = {
    vpc-cni = {
      before_compute = true
    }
    kube-proxy             = {}
    coredns                = {}
    eks-pod-identity-agent = {}
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_ARM_64_STANDARD"
      instance_types = [var.node_instance_type]

      min_size     = 2
      max_size     = 3
      desired_size = 2
    }

    jobs = {
      ami_type       = "AL2023_ARM_64_STANDARD"
      instance_types = ["t4g.medium"]
      capacity_type  = "SPOT"

      min_size     = 0
      max_size     = 4
      desired_size = 0

      labels = { work = "jobs" }
      taints = { jobs = { key = "work", value = "jobs", effect = "NO_SCHEDULE" } }
    }
  }
}
