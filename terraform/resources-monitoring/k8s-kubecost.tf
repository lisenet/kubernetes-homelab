resource "kubernetes_namespace_v1" "kubecost" {
  metadata {
    name = "kubecost"
  }
}

resource "kubernetes_persistent_volume_v1" "kubecost_nfs" {
  metadata {
    name = "kubecost-nfs-pv"
  }

  spec {
    capacity = {
      storage = "10Gi"
    }

    access_modes = ["ReadWriteOnce"]
    persistent_volume_reclaim_policy = "Retain"

    persistent_volume_source {
      nfs {
        server = "10.11.1.21"
        path   = "/mnt/nfs/kubecost"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "kubecost_nfs" {
  metadata {
    name      = "kubecost-nfs-pvc"
    namespace  = kubernetes_namespace_v1.kubecost.metadata[0].name
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "10Gi"
      }
    }

    volume_name = kubernetes_persistent_volume_v1.kubecost_nfs.metadata[0].name
  }
}

resource "helm_release" "kubecost" {
  name       = "kubecost"
  chart      = "kubecost"
  repository = "https://kubecost.github.io/kubecost"
  namespace  = kubernetes_namespace_v1.kubecost.metadata[0].name
  version    = "3.3.2"

  values = [
    file("../../charts/kubecost/helm-values.yaml")
  ]

  depends_on = [kubernetes_persistent_volume_claim_v1.kubecost_nfs]
}
