{{/*
Expand the name of the chart.
*/}}
{{- define "elasticsearch.name" -}}
{{- $e := (index .Values "elasticsearch" | default dict) -}}
{{- default "elasticsearch" ($e.nameOverride | default "") | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "elasticsearch.fullname" -}}
{{- $e := (index .Values "elasticsearch" | default dict) -}}
{{- if $e.fullnameOverride }}
{{- $e.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default "elasticsearch" ($e.nameOverride | default "") }}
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
{{- define "elasticsearch.chart" -}}
{{- printf "%s-%s" "elasticsearch" .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "elasticsearch.labels" -}}
helm.sh/chart: {{ include "elasticsearch.chart" . }}
{{ include "elasticsearch.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "elasticsearch.selectorLabels" -}}
app.kubernetes.io/name: {{ include "elasticsearch.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Master selector labels
*/}}
{{- define "elasticsearch.masterSelectorLabels" -}}
{{ include "elasticsearch.selectorLabels" . }}
app.kubernetes.io/component: master
{{- end }}

{{/*
Data selector labels
*/}}
{{- define "elasticsearch.dataSelectorLabels" -}}
{{ include "elasticsearch.selectorLabels" . }}
app.kubernetes.io/component: data
{{- end }}

{{/*
Master fully qualified app name
*/}}
{{- define "elasticsearch.master.fullname" -}}
{{- $e := (index .Values "elasticsearch" | default dict) -}}
{{- if (($e.master | default dict).fullnameOverride) }}
{{- ($e.master | default dict).fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" (include "elasticsearch.fullname" .) "master" | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Data fully qualified app name
*/}}
{{- define "elasticsearch.data.fullname" -}}
{{- $e := (index .Values "elasticsearch" | default dict) -}}
{{- if (($e.data | default dict).fullnameOverride) }}
{{- ($e.data | default dict).fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" (include "elasticsearch.fullname" .) "data" | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Elasticsearch service port
*/}}
{{- define "elasticsearch.servicePort" -}}
{{- default 9200 (((index .Values "elasticsearch" | default dict).service | default dict).port | default "") }}
{{- end }}

{{/*
Master service name (headless)
*/}}
{{- define "elasticsearch.masterService" -}}
{{- printf "%s-master" (include "elasticsearch.fullname" .) }}
{{- end }}

{{/*
Data service name
*/}}
{{- define "elasticsearch.dataService" -}}
{{- printf "%s-data" (include "elasticsearch.fullname" .) }}
{{- end }}
