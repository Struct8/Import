# To Store the Terraform state file on AWS S3 bucket and implement state locking through DynamoDB
# You can create your own bucket and DynamoDB and replace the name with your bucket and DynamoDB table
terraform {

  required_version = ">= 1.0"
  required_providers {
    aws = {
      version = "~> 6.0"
      source  = "hashicorp/aws"
    }
  }
}