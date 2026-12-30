resource "helm_release" "x509_certificate_exporter" {
  name       = "x509-certificate-exporter"
  chart      = "x509-certificate-exporter"
  repository = "https://charts.enix.io/"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  version    = "4.2.7"

  values = [
    file("../../charts/x509-certificate-exporter/helm-values.yaml")
  ]
}
