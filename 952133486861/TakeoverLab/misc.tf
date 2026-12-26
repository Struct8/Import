# data.archive_file.worker
data "archive_file" "worker" {
  type        = "zip"
  source_dir  = "./src/worker"
  output_path = "./build/worker.zip"
}
