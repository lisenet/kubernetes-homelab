resource "helm_release" "alloy" {
  name       = "alloy"
  chart      = "alloy"
  repository = "https://grafana.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.logging.metadata[0].name
  version    = "1.17.0"

  values = [
    file("../../charts/alloy/helm-values.yaml")
  ]
}
