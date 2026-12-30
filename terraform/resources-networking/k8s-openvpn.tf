resource "kubernetes_namespace_v1" "openvpn" {
  metadata {
    name = "openvpn"
  }
}

resource "kubernetes_persistent_volume_v1" "openvpn_nfs" {
  metadata {
    name = "openvpn-nfs-pv"
  }

  spec {
    capacity = {
      storage = "1Gi"
    }

    access_modes = ["ReadWriteOnce"]
    persistent_volume_reclaim_policy = "Retain"

    persistent_volume_source {
      nfs {
        server = "10.11.1.21"
        path   = "/mnt/nfs/openvpn"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "openvpn_nfs" {
  metadata {
    name      = "openvpn-nfs-pvc"
    namespace  = kubernetes_namespace_v1.openvpn.metadata[0].name
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "1Gi"
      }
    }

    volume_name = kubernetes_persistent_volume_v1.openvpn_nfs.metadata[0].name
  }
}
