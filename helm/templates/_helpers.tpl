{{- define "node-api.name" -}}
node-api
{{- end }}

{{- define "node-api.fullname" -}}
{{ include "node-api.name" . }}
{{- end }}
