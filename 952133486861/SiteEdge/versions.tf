terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

# The certificate and the web ACL of a distribution live in us-east-1.
provider "aws" {
  alias  = "global"
  region = "us-east-1"
}
