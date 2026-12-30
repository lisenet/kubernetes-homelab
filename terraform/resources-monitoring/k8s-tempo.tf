resource "helm_release" "tempo" {
  name       = "tempo"
  chart      = "tempo"
  repository = "https://grafana-community.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  version    = "3.2.2"

  values = [
    file("../../charts/tempo/helm-values.yaml")
  ]
}
