terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
    oci = {
      source  = "oracle/oci"
      version = "9.13.0"
    }
  }

  backend "s3" {
    bucket  = "struct8-import"
    key     = "952133486861/stateLabDomainK/main.tfstate"
    region  = "us-west-2"
    encrypt = true
  }
}
