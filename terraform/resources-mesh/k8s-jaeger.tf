resource "helm_release" "jaeger" {
  name       = "jaeger"
  chart      = "jaeger"
  repository = "https://jaegertracing.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.istio-system.metadata[0].name
  version    = "4.21.0"

  values = [
    file("../../charts/jaeger/helm-values.yaml")
  ]
}
