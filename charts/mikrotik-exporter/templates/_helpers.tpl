{{- define "mikrotik-exporter.name" -}}
mikrotik-exporter
{{- end }}

{{- define "mikrotik-exporter.labels" -}}
app: {{ include "mikrotik-exporter.name" . }}
{{- end }}
