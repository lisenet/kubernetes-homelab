resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  chart      = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  version    = "3.14.0"

  values = [
    file("../../charts/metrics-server/helm-values.yaml")
  ]
}
