resource "google_project_service" "cloudkms" {
  disable_on_destroy = false
  service            = "cloudkms.googleapis.com"
}
