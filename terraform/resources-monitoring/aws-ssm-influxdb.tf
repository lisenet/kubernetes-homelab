resource "aws_ssm_parameter" "influxdb_username" {
  name   = "/homelab/influxdb/username"
  type   = "SecureString"
  value  = var.influxdb_username
  region = "eu-west-2"
}

resource "aws_ssm_parameter" "influxdb_password" {
  name   = "/homelab/influxdb/password"
  type   = "SecureString"
  value  = var.influxdb_password
  region = "eu-west-2"
}
