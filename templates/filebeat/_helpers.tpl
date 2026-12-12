{{/*
Expand the name of the chart.
*/}}
{{- define "filebeat.name" -}}
{{- $f := (index .Values "filebeat" | default dict) -}}
{{- default .Chart.Name ($f.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "filebeat.fullname" -}}
{{- $f := (index .Values "filebeat" | default dict) -}}
{{- if $f.fullnameOverride }}
{{- $f.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name ($f.nameOverride | default "") }}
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
{{- define "filebeat.labels" -}}
{{ include "gpa-stack.labels" . }}
app.kubernetes.io/component: filebeat
{{- end }}

{{/*
Selector labels
*/}}
{{- define "filebeat.selectorLabels" -}}
app.kubernetes.io/name: {{ include "filebeat.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: filebeat
{{- end }}

{{/*
Create the service account name
*/}}
{{- define "filebeat.serviceAccountName" -}}
{{- $f := (index .Values "filebeat" | default dict) -}}
{{- if $f.serviceAccount.create }}
{{- default (include "filebeat.fullname" .) ($f.serviceAccount.name | default "") }}
{{- else }}
{{- default "default" ($f.serviceAccount.name | default "") }}
{{- end }}
{{- end }}
