{{/*
Expand the name of the chart.
*/}}
{{- define "prometheus.name" -}}
{{- $p := (index .Values "prometheus" | default dict) -}}
{{- default .Chart.Name ($p.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "prometheus.fullname" -}}
{{- $p := (index .Values "prometheus" | default dict) -}}
{{- if $p.fullnameOverride }}
{{- $p.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name ($p.nameOverride | default "") }}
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
{{- define "prometheus.labels" -}}
{{ include "gpa-stack.labels" . }}
app.kubernetes.io/component: prometheus
{{- end }}

{{/*
Selector labels
*/}}
{{- define "prometheus.selectorLabels" -}}
app.kubernetes.io/name: {{ include "prometheus.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: prometheus
{{- end }}

{{/*
Create the service name
*/}}
{{- define "prometheus.serviceName" -}}
{{- printf "%s-svc" (include "prometheus.fullname" .) }}
{{- end }}

{{/*
Create the service account name
*/}}
{{- define "prometheus.serviceAccountName" -}}
{{- $p := (index .Values "prometheus" | default dict) -}}
{{- if $p.serviceAccount.create }}
{{- default (include "prometheus.fullname" .) ($p.serviceAccount.name | default "") }}
{{- else }}
{{- default "default" ($p.serviceAccount.name | default "") }}
{{- end }}
{{- end }}
