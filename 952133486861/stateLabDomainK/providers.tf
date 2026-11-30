# --- Main Cloud Provider ---
provider "aws" {
  region = "us-east-1"
}

# --- Extra Providers ---
provider "oci" {
  region = "sa-saopaulo-1"
}
