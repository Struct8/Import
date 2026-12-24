project_name = "s8eks"
environment  = "dev"
aws_region   = "us-west-2"

# Public IP of the operator, the only address that reaches the Kubernetes API.
cluster_endpoint_public_access_cidrs = ["203.0.113.10/32"]
