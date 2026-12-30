resource "kubernetes_namespace_v1" "falco" {
  metadata {
    name = "falco"
  }
}

resource "helm_release" "falco" {
  name       = "falco"
  chart      = "falco"
  repository = "https://falcosecurity.github.io/charts"
  namespace  = kubernetes_namespace_v1.falco.metadata[0].name
  version    = "9.2.2"

  values = [
    file("../../charts/falco/helm-values.yaml")
  ]
}
