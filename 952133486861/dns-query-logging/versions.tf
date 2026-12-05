terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }

  backend "s3" {
    bucket         = "struct8-import"
    key            = "952133486861/dns-query-logging/main.tfstate"
    region         = "us-west-2"
    dynamodb_table = "Tableim"
    encrypt        = true
  }
}
