{{/*
Expand the name of the chart.
*/}}
{{- define "grafana.name" -}}
{{- $g := (index .Values "grafana" | default dict) -}}
{{- default .Chart.Name ($g.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "grafana.fullname" -}}
{{- $g := (index .Values "grafana" | default dict) -}}
{{- if $g.fullnameOverride }}
{{- $g.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name ($g.nameOverride | default "") }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "grafana.labels" -}}
{{ include "gpa-stack.labels" . }}
app.kubernetes.io/component: grafana
{{- end }}

{{/*
Selector labels
*/}}
{{- define "grafana.selectorLabels" -}}
app.kubernetes.io/name: {{ include "grafana.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: grafana
{{- end }}

{{/*
Create the service name
*/}}
{{- define "grafana.serviceName" -}}
{{- printf "%s-svc" (include "grafana.fullname" .) }}
{{- end }}

{{/*
Create the service account name
*/}}
{{- define "grafana.serviceAccountName" -}}
{{- $g := (index .Values "grafana" | default dict) -}}
{{- if $g.serviceAccount.create }}
{{- default (include "grafana.fullname" .) ($g.serviceAccount.name | default "") }}
{{- else }}
{{- default "default" ($g.serviceAccount.name | default "") }}
{{- end }}
{{- end }}
