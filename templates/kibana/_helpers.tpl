{{/*
Expand the name of the chart.
*/}}
{{- define "kibana.name" -}}
{{- $k := (index .Values "kibana" | default dict) -}}
{{- default .Chart.Name ($k.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "kibana.fullname" -}}
{{- $k := (index .Values "kibana" | default dict) -}}
{{- if $k.fullnameOverride }}
{{- $k.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name ($k.nameOverride | default "") }}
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
{{- define "kibana.labels" -}}
{{ include "gpa-stack.labels" . }}
app.kubernetes.io/component: kibana
{{- end }}

{{/*
Selector labels
*/}}
{{- define "kibana.selectorLabels" -}}
app.kubernetes.io/name: {{ include "kibana.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: kibana
{{- end }}

{{/*
Create the service name
*/}}
{{- define "kibana.serviceName" -}}
{{- printf "%s-svc" (include "kibana.fullname" .) }}
{{- end }}
