resource "aws_ssm_parameter" "mikrotik_exporter_password" {
  name   = "/homelab/mikrotik_exporter/password"
  type   = "SecureString"
  value  = var.mikrotik_exporter_password
  region = "eu-west-2"
}
