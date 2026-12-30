resource "helm_release" "pyroscope" {
  name       = "pyroscope"
  chart      = "pyroscope"
  repository = "https://grafana.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  version    = "2.5.1"

  values = [
    file("../../charts/pyroscope/helm-values.yaml")
  ]
}
