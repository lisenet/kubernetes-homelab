resource "helm_release" "metallb" {
  name             = "metallb"
  chart            = "metallb"
  repository       = "https://metallb.github.io/metallb"
  namespace        = "metallb-system"
  create_namespace = true
  version          = "0.16.2"

  values = [
    file("../../charts/metallb/helm-values.yaml")
  ]

  depends_on = [
    helm_release.calico
  ]
}

data "kubectl_path_documents" "metallb" {
  pattern          = "../../charts/metallb/ipaddresspool.yaml"
  disable_template = true
}

# MetalLB remains idle until configured
resource "kubectl_manifest" "metallb" {
  for_each  = data.kubectl_path_documents.metallb.manifests
  yaml_body = each.value

  depends_on = [
    helm_release.metallb
  ]
}
