resource "helm_release" "trivy_ui" {
  name       = "trivy-ui"
  chart      = "trivy-ui"
  repository = "https://locustbaby.github.io/trivy-ui/"
  namespace  = kubernetes_namespace_v1.trivy.metadata[0].name
  version    = "0.0.4"

  values = [
    file("../../charts/trivy-ui/helm-values.yaml")
  ]
}

