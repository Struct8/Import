resource "aws_secretsmanager_secret" "secrets-lab_partner-token" {
  name                           = "secrets-lab/partner-token"
  description                    = "Token of the partner API, changed on the diagram"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 0
  tags = {
    Project        = "secrets-lab"
    Name           = "secrets-lab/partner-token"
    State          = "SecretsLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_secretsmanager_secret_version" "partner" {
  secret_id = aws_secretsmanager_secret.secrets-lab_partner-token.id
  lifecycle {
    ignore_changes = [secret_string]
  }
}
