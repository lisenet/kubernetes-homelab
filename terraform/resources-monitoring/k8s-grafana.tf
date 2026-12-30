resource "kubernetes_secret_v1" "grafana_admin_credentials" {
  metadata {
    name      = "grafana-admin-credentials"
    namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
    labels = {
      app = "grafana"
    }
  }

  type = "Opaque"

  # SSM parameters are base64 encoded, do not double-encode here.
  data = {
    GRAFANA_ADMIN_USERNAME = aws_ssm_parameter.grafana_admin_username.value
    GRAFANA_ADMIN_PASSWORD = aws_ssm_parameter.grafana_admin_password.value
  }
}
resource "kubernetes_secret_v1" "grafana_iam_cloudwatch" {
  metadata {
    name      = "grafana-iam-cloudwatch"
    namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
    labels = {
      app = "grafana"
    }
  }

  type = "Opaque"

  # SSM parameters are base64 encoded, do not double-encode here.
  data = {
    GRAFANA_IAM_ACCESS_KEY = aws_ssm_parameter.grafana_iam_access_key.value
    GRAFANA_IAM_SECRET_KEY = aws_ssm_parameter.grafana_iam_secret_key.value
  }
}

resource "kubernetes_secret_v1" "influxdb_credentials" {
  metadata {
    name      = "influxdb-credentials"
    namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
    labels = {
      app = "grafana"
    }
  }
  
  type = "Opaque"

  # SSM parameters are base64 encoded, do not double-encode here.
  data = {
    INFLUXDB_USERNAME = aws_ssm_parameter.influxdb_username.value
    INFLUXDB_PASSWORD = aws_ssm_parameter.influxdb_password.value
  }
}

resource "helm_release" "grafana" {
  name       = "grafana"
  chart      = "grafana"
  repository = "https://grafana-community.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  version    = "15.5.4"

  values = [
    file("../../charts/grafana/helm-values.yaml")
  ]

  depends_on = [kubernetes_secret_v1.grafana_admin_credentials]
}
