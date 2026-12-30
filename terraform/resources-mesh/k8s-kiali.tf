resource "helm_release" "kiali" {
  name       = "kiali"
  chart      = "kiali-server"
  repository = "https://kiali.org/helm-charts"
  namespace  = kubernetes_namespace_v1.istio-system.metadata[0].name
  version    = "2.36.1"

  values = [
    file("../../charts/kiali/helm-values.yaml")
  ]
}
