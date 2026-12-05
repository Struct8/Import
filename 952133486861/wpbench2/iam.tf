resource "aws_iam_instance_profile" "wpbench2-asg_profile" {
  name = "wpbench2-asg_profile"
  role = aws_iam_role.wpbench2-asg_role.name
  tags = {
    Name           = "wpbench2-asg_profile"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

data "aws_iam_policy_document" "autoscaling_group_wpbench2-asg_st_wpbench2_doc" {
  statement {
    sid       = "AllowRDSSecretAccesswpbench2db"
    effect    = "Allow"
    actions   = ["secretsmanager:DescribeSecret", "secretsmanager:GetSecretValue"]
    resources = [aws_db_instance.wpbench2-db.master_user_secret[0].secret_arn]
  }
  statement {
    sid       = "AllowEFSBasicAccess"
    effect    = "Allow"
    actions   = ["elasticfilesystem:ClientMount", "elasticfilesystem:ClientRootAccess", "elasticfilesystem:ClientWrite"]
    resources = ["${aws_efs_file_system.wpbench2-efs.arn}:*"]
  }
}

resource "aws_iam_policy" "autoscaling_group_wpbench2-asg_st_wpbench2" {
  name        = "autoscaling_group_wpbench2-asg_st_wpbench2"
  description = "Access Policy for wpbench2-asg"
  policy      = data.aws_iam_policy_document.autoscaling_group_wpbench2-asg_st_wpbench2_doc.json
}

resource "aws_iam_role" "wpbench2-asg_role" {
  name = "wpbench2-asg_role"
  assume_role_policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
})
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "wpbench2-asg_role"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_iam_role_policy_attachment" "AmazonSSMManagedInstanceCore_to_wpbench2-asg_attach" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.wpbench2-asg_role.name
}

resource "aws_iam_role_policy_attachment" "autoscaling_group_wpbench2-asg_st_wpbench2_attach" {
  policy_arn = aws_iam_policy.autoscaling_group_wpbench2-asg_st_wpbench2.arn
  role       = aws_iam_role.wpbench2-asg_role.name
}

resource "aws_acm_certificate" "wpbench2-cert" {
  domain_name       = "sub2.cloudman.pro"
  key_algorithm     = "RSA_2048"
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
  options {
    certificate_transparency_logging_preference = "ENABLED"
  }
  tags = {
    Name           = "wpbench2-cert"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_acm_certificate_validation" "Validation_wpbench2-cert" {
  certificate_arn         = aws_acm_certificate.wpbench2-cert.arn
  validation_record_fqdns = [for record in aws_route53_record.Route53_Record_wpbench2-cert_sub2_cloudman_pro : record.fqdn]
}
