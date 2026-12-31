name_prefix = "eks-us-dev"

vpc_cidr              = "10.100.0.0/16"
private_subnets_cidrs = ["10.100.0.0/18", "10.100.64.0/18", "10.100.128.0/18"]
public_subnets_cidrs  = ["10.100.192.0/20", "10.100.208.0/20", "10.100.224.0/20"]
azs                   = ["us-east-2a", "us-east-2b", "us-east-2c"]

eks_enabled_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
eks_service_ipv4_cidr = "10.190.0.0/16"

instance_types = ["m7i.xlarge"]

eks_public_access_cidrs = [
  "0.0.0.0/0"
]

eks_version = "1.35"

eks_addon_version_kube_proxy                      = "v1.35.3-eksbuild.75"
eks_addon_version_core_dns                        = "v1.13.2-eksbuild.82"
eks_addon_version_ebs_csi_driver                  = "v1.70.0-eksbuild.1"
eks_addon_version_snapshot_controller             = "v8.7.1-eksbuild.1"
eks_addon_version_amazon_cloudwatch_observability = "v8.0.1-eksbuild.1"
eks_addon_version_metrics_server                  = "v0.9.2-eksbuild.1"
eks_addon_version_kube_state_metrics              = "v2.21.0-eksbuild.3"
