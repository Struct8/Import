module "app_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket = local.bucket_name

  # Lets the destroy remove the objects the application wrote.
  force_destroy = true

  versioning = {
    enabled = true
  }
}
