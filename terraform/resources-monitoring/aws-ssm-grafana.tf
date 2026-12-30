resource "aws_ssm_parameter" "grafana_admin_username" {
  name   = "/homelab/grafana/admin_username"
  type   = "SecureString"
  value  = var.grafana_admin_username
  region = "eu-west-2"
}

resource "aws_ssm_parameter" "grafana_admin_password" {
  name   = "/homelab/grafana/admin_password"
  type   = "SecureString"
  value  = var.grafana_admin_password
  region = "eu-west-2"
}

resource "aws_ssm_parameter" "grafana_iam_access_key" {
  name   = "/homelab/grafana/iam_access_key"
  type   = "SecureString"
  value  = var.grafana_iam_access_key
  region = "eu-west-2"
}

resource "aws_ssm_parameter" "grafana_iam_secret_key" {
  name   = "/homelab/grafana/iam_secret_key"
  type   = "SecureString"
  value  = var.grafana_iam_secret_key
  region = "eu-west-2"
}
