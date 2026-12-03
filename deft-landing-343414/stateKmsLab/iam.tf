resource "google_kms_crypto_key" "kms-lab-key" {
  name                          = "kms-lab-key"
  deletion_policy               = "DELETE"
  import_only                   = false
  key_ring                      = google_kms_key_ring.kms-lab-ring.id
  purpose                       = "ENCRYPT_DECRYPT"
  skip_initial_version_creation = true
  labels = {
    struct8_state   = "statekmslab"
    struct8_creator = "contato_struct"
  }
  depends_on = [google_project_service.cloudkms]
}

resource "google_kms_key_ring" "kms-lab-ring" {
  name       = "kms-lab-ring"
  location   = "us-central1"
  depends_on = [google_project_service.cloudkms]
}
