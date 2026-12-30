resource "kubernetes_namespace_v1" "trivy" {
  metadata {
    name = "trivy-system"
  }
}

resource "helm_release" "trivy" {
  name       = "trivy-operator"
  chart      = "trivy-operator"
  repository = "https://aquasecurity.github.io/helm-charts/"
  namespace  = kubernetes_namespace_v1.trivy.metadata[0].name
  version    = "0.39.0"

  values = [
    file("../../charts/trivy/helm-values.yaml")
  ]
}

