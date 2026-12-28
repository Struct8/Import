resource "aws_secretsmanager_secret" "partner" {
  name                    = "secrets-lab/partner-token"
  description             = "Token of the partner API"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "partner" {
  secret_id     = aws_secretsmanager_secret.partner.id
  secret_string = var.partner_token
}

resource "aws_ssm_parameter" "webhook" {
  name        = "/secrets-lab/webhook-key"
  description = "Key of the webhook"
  type        = "SecureString"
  value       = var.webhook_key
}
