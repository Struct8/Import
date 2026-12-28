moved {
  from = aws_secretsmanager_secret_version.secrets-lab_partner-token_version
  to   = aws_secretsmanager_secret_version.partner
}

moved {
  from = aws_secretsmanager_secret.partner
  to   = aws_secretsmanager_secret.secrets-lab_partner-token
}
