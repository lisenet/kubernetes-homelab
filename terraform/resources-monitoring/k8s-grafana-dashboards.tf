locals {
  grafana_dashboards = fileset("../../charts/grafana/dashboards", "*.json")
}

resource "kubernetes_config_map_v1" "grafana_dashboards" {
  for_each = local.grafana_dashboards

  metadata {
    name      = "grafana-dashboards-${replace(each.key, ".json", "")}"
    namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
    labels = {
      grafana_dashboard = "true"
    }
  }

  data = {
    "${each.key}" = file("../../charts/grafana/dashboards/${each.key}")
  }
}
