resource "helm_release" "headlamp" {
  name       = "headlamp"
  chart      = "headlamp"
  repository = "https://kubernetes-sigs.github.io/headlamp/"
  namespace  = "kube-system"
  version    = "0.47.0"

  values = [
    file("../../charts/headlamp/helm-values.yaml")
  ]
}

output "create_headlamp_service_account_token" {
  value = <<EOF

kubectl create token headlamp-admin -n kube-system
EOF
}
