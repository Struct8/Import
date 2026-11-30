terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "9.13.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.0.6"
    }
  }
  backend "s3" {
    bucket  = "struct8-import"
    key     = "ocid1.tenancy.oc1..aaaaaaaatilrhjgqme27nbrw5y2cnieomvuheg2oqnlvoakkjvw2afaqjzca/stateLabDomainC/main.tfstate"
    region  = "us-west-2"
    encrypt = true
  }
}
