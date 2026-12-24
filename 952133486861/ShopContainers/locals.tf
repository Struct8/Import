locals {
  public_subnets = {
    a = { az = "${var.region}a", cidr = cidrsubnet(var.vpc_cidr, 8, 1) }
    b = { az = "${var.region}b", cidr = cidrsubnet(var.vpc_cidr, 8, 2) }
  }

  # Answers 200 to every path, the health check included.
  server = <<-PY
    import sys
    from http.server import BaseHTTPRequestHandler, HTTPServer
    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            self.send_response(200)
            self.end_headers()
            self.wfile.write(sys.argv[2].encode() if len(sys.argv) > 2 else b"ok")
    HTTPServer(("", int(sys.argv[1])), Handler).serve_forever()
  PY

  # One item per service. The module creates everything a service needs from it.
  services = {
    web = {
      cpu           = 512
      memory        = 1024
      desired_count = 1
      command       = ["python", "-c", local.server, "8080", "web"]
      route         = { port = 8080, path = "/*", priority = 200 }
      environment   = { ASSETS_BUCKET = aws_s3_bucket.assets.bucket }
    }
    api = {
      cpu           = 256
      memory        = 512
      desired_count = 1
      command       = ["python", "-c", local.server, "9000", "api"]
      route         = { port = 9000, path = "/api/*", priority = 100 }
      environment   = { LOG_LEVEL = "info" }
      scaling       = { min = 1, max = 3, cpu_target = 60 }
    }
    reports = {
      cpu           = 256
      memory        = 512
      desired_count = 1
      command       = ["python", "-c", local.server, "7000", "reports"]
      route         = { port = 7000, path = "/reports/*", priority = 150 }
      environment   = { LOG_LEVEL = "debug" }
    }
    worker = {
      cpu           = 256
      memory        = 512
      desired_count = 1
      command       = ["sh", "-c", "while true; do echo working; sleep 30; done"]
      environment   = { CONCURRENCY = "4", QUEUE_URL = aws_sqs_queue.jobs.url }
    }
  }
}
