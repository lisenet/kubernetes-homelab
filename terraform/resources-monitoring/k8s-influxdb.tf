resource "kubernetes_namespace_v1" "speedtest" {
  metadata {
    name = "speedtest"
  }
}

resource "kubernetes_persistent_volume_v1" "influxdb_nfs" {
  metadata {
    name = "influxdb-nfs-pv"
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
        path   = "/mnt/nfs/influxdb"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "influxdb_nfs" {
  metadata {
    name      = "influxdb-nfs-pvc"
    namespace  = kubernetes_namespace_v1.speedtest.metadata[0].name
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "1Gi"
      }
    }

    volume_name = kubernetes_persistent_volume_v1.influxdb_nfs.metadata[0].name
  }
}

resource "kubernetes_secret_v1" "influxdb_speedtest_credentials" {
  metadata {
    name      = "influxdb-credentials"
    namespace  = kubernetes_namespace_v1.speedtest.metadata[0].name
    labels = {
      app = "speedtest"
    }
  }

  type = "Opaque"

  # SSM parameters are base64 encoded, do not double-encode here.
  data = {
    INFLUXDB_USERNAME = aws_ssm_parameter.influxdb_username.value
    INFLUXDB_PASSWORD = aws_ssm_parameter.influxdb_password.value
  }
}

resource "helm_release" "influxdb" {
  name       = "influxdb2"
  chart      = "influxdb2"
  repository = "https://helm.influxdata.com/"
  namespace  = kubernetes_namespace_v1.speedtest.metadata[0].name
  version    = "2.1.2"

  values = [
    file("../../charts/influxdb/helm-values.yaml")
  ]

  depends_on = [kubernetes_persistent_volume_claim_v1.influxdb_nfs]
}
