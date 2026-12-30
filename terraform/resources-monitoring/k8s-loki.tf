resource "kubernetes_namespace_v1" "logging" {
  metadata {
    name = "logging"
  }
}

resource "kubernetes_persistent_volume_v1" "loki_nfs" {
  metadata {
    name = "loki-nfs-pv"
  }

  spec {
    capacity = {
      storage = "100Gi"
    }

    access_modes = ["ReadWriteOnce"]
    persistent_volume_reclaim_policy = "Retain"

    persistent_volume_source {
      nfs {
        server = "10.11.1.21"
        path   = "/mnt/nfs/loki"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "loki_nfs" {
  metadata {
    name      = "loki-nfs-pvc"
    namespace  = kubernetes_namespace_v1.logging.metadata[0].name
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "100Gi"
      }
    }

    volume_name = kubernetes_persistent_volume_v1.loki_nfs.metadata[0].name
  }
}

resource "helm_release" "loki" {
  name       = "loki"
  chart      = "loki"
  repository = "https://grafana-community.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.logging.metadata[0].name
  version    = "22.6.1"

  values = [
    file("../../charts/loki/helm-values.yaml")
  ]

  depends_on = [kubernetes_persistent_volume_claim_v1.loki_nfs]
}
