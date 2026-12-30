variable "grafana_admin_username" {
  description = "Grafana admin user name"
  type        = string
  sensitive   = true
}

variable "grafana_admin_password" {
  description = "Grafana admin user password"
  type        = string
  sensitive   = true
}

variable "grafana_iam_access_key" {
  description = "AWS IAM access key used by Grafana's CloudWatch datasource"
  type        = string
  sensitive   = true
}

variable "grafana_iam_secret_key" {
  description = "AWS IAM secret key used by Grafana's CloudWatch datasource"
  type        = string
  sensitive   = true
}

variable "mikrotik_exporter_username" {
  description = "MikroTik user name to use with MikroTik exporter"
  type        = string
  sensitive   = true
  default     = "prometheus"
}

variable "mikrotik_exporter_password" {
  description = "MikroTik user password to use with MikroTik exporter"
  type        = string
  sensitive   = true
}

variable "influxdb_username" {
  description = "InfluxDB user name"
  type        = string
  sensitive   = true
}

variable "influxdb_password" {
  description = "InfluxDB user password"
  type        = string
  sensitive   = true
}

variable "slack_api_url" {
  description = "Slack API URL to use with Alertmanager"
  type        = string
  sensitive   = true
}