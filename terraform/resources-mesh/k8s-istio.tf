resource "kubernetes_namespace_v1" "istio-system" {
  metadata {
    name = "istio-system"
  }
}

# https://istio.io/latest/docs/setup/install/helm/
resource "helm_release" "istio-base" {
  name       = "istio-base"
  chart      = "base"
  repository = "https://blob.istio.io/istio-release/charts"
  namespace  = kubernetes_namespace_v1.istio-system.metadata[0].name
  version    = "1.32.2"
}

resource "helm_release" "istiod" {
  name       = "istiod"
  chart      = "istiod"
  repository = "https://blob.istio.io/istio-release/charts"
  namespace  = helm_release.istio-base.namespace
  version    = "1.32.2"

  values = [
    file("../../charts/istio/helm-values-istiod.yaml")
  ]
}

resource "kubernetes_namespace_v1" "istio-ingress" {
  metadata {
    name = "istio-ingress"
    labels = {
      istio-injection = "enabled"
    }
  }
}

resource "helm_release" "istio-ingress" {
  name       = "istio-ingress"
  chart      = "gateway"
  repository = "https://blob.istio.io/istio-release/charts"
  namespace  = kubernetes_namespace_v1.istio-ingress.metadata[0].name
  version    = "1.32.2"
  values = [
    file("../../charts/istio/helm-values-ingressgateway.yaml")
  ]

  depends_on = [
    helm_release.istiod
  ]
}
