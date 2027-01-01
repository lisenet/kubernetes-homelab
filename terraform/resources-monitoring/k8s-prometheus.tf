resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "kubernetes_persistent_volume_v1" "prometheus_nfs" {
  metadata {
    name = "prometheus-nfs-pv"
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
        path   = "/mnt/nfs/prometheus"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "prometheus_nfs" {
  metadata {
    name      = "prometheus-nfs-pvc"
    namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "100Gi"
      }
    }

    volume_name = kubernetes_persistent_volume_v1.prometheus_nfs.metadata[0].name
  }
}

resource "helm_release" "prometheus" {
  name       = "prometheus"
  chart      = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  version    = "31.4.0"

  values = [
    file("../../charts/prometheus/helm-values.yaml")
  ]

  set = [
    {
      name  = "alertmanager.config.receivers[0].slack_configs[0].api_url"
      value = var.slack_api_url
    }
  ]

  depends_on = [kubernetes_persistent_volume_claim_v1.prometheus_nfs]
}
