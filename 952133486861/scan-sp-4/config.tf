resource "aws_ssm_parameter" "CogClientDicionario" {
  name      = "ParameterSSM_CogClientDicionario"
  data_type = "text"
  tier      = "Standard"
  type      = "String"
  value     = "imported_value_not_managed_here"
  lifecycle {
    ignore_changes = [value]
  }
  tags = {
    Name           = "CogClientDicionario"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_ssm_parameter" "CogUPoolOIC" {
  name      = "ParameterSSM_CogUPoolOIC"
  data_type = "text"
  tier      = "Standard"
  type      = "String"
  value     = "imported_value_not_managed_here"
  lifecycle {
    ignore_changes = [value]
  }
  tags = {
    Name           = "CogUPoolOIC"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}
