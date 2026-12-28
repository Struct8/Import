resource "aws_ssm_parameter" "webhook" {
  name        = "/secrets-lab/webhook-key"
  description = "Key of the webhook"
  type        = "SecureString"
  value       = "imported_value_not_managed_here"
  lifecycle {
    ignore_changes = [value]
  }
  tags = {
    Project        = "secrets-lab"
    Name           = "webhook"
    State          = "SecretsLab"
    Struct8Creator = "Contato Struct"
  }
}
