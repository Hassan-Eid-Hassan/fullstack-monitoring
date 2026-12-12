{{/*
Expand the name of the chart.
*/}}
{{- define "msteams.name" -}}
{{- $m := (index $.Values "msteams" | default dict) -}}
{{- default "prometheus-msteams" ($m.nameOverride | default "") | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified msteams.name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "msteams.fullname" -}}
{{- $m := (index $.Values "msteams" | default dict) -}}
{{- if $m.fullnameOverride -}}
{{- $m.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default "prometheus-msteams" ($m.nameOverride | default "") -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "msteams.chart" -}}
{{- printf "%s-%s" "prometheus-msteams" .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "msteams.labels" -}}
helm.sh/chart: {{ include "msteams.chart" . }}
{{ include "msteams.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "msteams.selectorLabels" -}}
app.kubernetes.io/name: {{ include "msteams.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app: {{ include "msteams.name" . }}
release: {{ .Release.Name }}
{{- end }}
