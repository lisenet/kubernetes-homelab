resource "helm_release" "calico_crds" {
  name       = "calico-crds"
  chart      = "crd.projectcalico.org.v1"
  repository = "https://docs.tigera.io/calico/charts"
  version    = "v3.32.4"
}

resource "helm_release" "calico" {
  name             = "calico"
  chart            = "tigera-operator"
  repository       = "https://docs.tigera.io/calico/charts"
  namespace        = "tigera-operator"
  create_namespace = true
  version          = "v3.33.1"

  values = [
    file("../../charts/calico/helm-values.yaml")
  ]

  depends_on = [
    helm_release.calico_crds
  ]
}
