variable "project_name" {
  description = "Prefix of every resource name."
  type        = string
  default     = "s8eks"
}

variable "environment" {
  description = "Environment name, part of every resource name."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS Region of the whole lab."
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.60.0.0/16"
}

variable "kubernetes_version" {
  description = "Kubernetes version of the EKS cluster."
  type        = string
  default     = "1.36"
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public endpoint of the Kubernetes API."
  type        = list(string)
}

variable "node_instance_type" {
  description = "Instance type of the managed node group (Graviton, arm64)."
  type        = string
  default     = "t4g.medium"
}

variable "db_instance_class" {
  description = "Instance class of the PostgreSQL database."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_engine_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "17"
}
