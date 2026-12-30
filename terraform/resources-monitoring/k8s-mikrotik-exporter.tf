resource "helm_release" "mikrotik_exporter" {
  name       = "mikrotik-exporter"
  chart      = "../../charts/mikrotik-exporter"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name

  values = [
    file("../../charts/mikrotik-exporter/helm-values.yaml")
  ]

  set = [
    {
      name  = "secret.password"
      value = aws_ssm_parameter.mikrotik_exporter_password.value
    }
  ]

}
