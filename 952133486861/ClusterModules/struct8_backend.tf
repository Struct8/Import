# Written by Struct8: where Terraform keeps the state of this folder.
# Keep this file as it is. Struct8 refuses code that changes or removes it.
terraform {
  backend "s3" {
    bucket         = "struct8-import"
    key            = "952133486861/ClusterModules/main.tfstate"
    region         = "us-west-2"
    encrypt        = true
  }
}
