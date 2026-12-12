{{/*
Expand the name of the chart.
*/}}
{{- define "alertmanager.name" -}}
{{- $a := (index .Values "alertmanager" | default dict) -}}
{{- default .Chart.Name ($a.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "alertmanager.fullname" -}}
{{- $a := (index .Values "alertmanager" | default dict) -}}
{{- if $a.fullnameOverride }}
{{- $a.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name ($a.nameOverride | default "") }}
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
{{- define "alertmanager.labels" -}}
{{ include "gpa-stack.labels" . }}
app.kubernetes.io/component: alertmanager
{{- end }}

{{/*
Selector labels
*/}}
{{- define "alertmanager.selectorLabels" -}}
app.kubernetes.io/name: {{ include "alertmanager.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: alertmanager
{{- end }}

{{/*
Create the service name
*/}}
{{- define "alertmanager.serviceName" -}}
{{- printf "%s-svc" (include "alertmanager.fullname" .) }}
{{- end }}

{{/*
Create the service account name
*/}}
{{- define "alertmanager.serviceAccountName" -}}
{{- $a := (index .Values "alertmanager" | default dict) -}}
{{- if $a.serviceAccount.create }}
{{- default (include "alertmanager.fullname" .) ($a.serviceAccount.name | default "") }}
{{- else }}
{{- default "default" ($a.serviceAccount.name | default "") }}
{{- end }}
{{- end }}
