terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket  = "struct8-import"
    key     = "952133486861/SecretsLab/main.tfstate"
    region  = "us-west-2"
    encrypt = true
  }
}
