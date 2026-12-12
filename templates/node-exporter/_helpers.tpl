{{/*
Expand the name of the chart.
*/}}
{{- define "nodeExporter.name" -}}
{{- $n := (index $.Values "nodeExporter" | default dict) -}}
{{- default "node-exporter" ($n.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "nodeExporter.fullname" -}}
{{- $n := (index $.Values "nodeExporter" | default dict) -}}
{{- if $n.fullnameOverride }}
{{- $n.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default "node-exporter" ($n.nameOverride | default "") }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "nodeExporter.chart" -}}
{{- printf "%s-%s" "node-exporter" .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "nodeExporter.labels" -}}
helm.sh/chart: {{ include "nodeExporter.chart" . }}
{{ include "nodeExporter.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "nodeExporter.selectorLabels" -}}
app.kubernetes.io/name: {{ include "nodeExporter.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app: {{ include "nodeExporter.name" . }}
release: {{ .Release.Name }}
{{- end }}

{{/*
Node exporter service port
*/}}
{{- define "nodeExporter.servicePort" -}}
{{- default 9100 (((index $.Values "nodeExporter" | default dict).service | default dict).port | default "") }}
{{- end }}
