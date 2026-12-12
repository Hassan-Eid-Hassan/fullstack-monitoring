{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "kube-state-metrics.name" -}}
{{- $k := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- default "kube-state-metrics" ($k.nameOverride | default "") | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "kube-state-metrics.fullname" -}}
{{- $k := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- if $k.fullnameOverride -}}
{{- $k.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default "kube-state-metrics" ($k.nameOverride | default "") -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define "kube-state-metrics.serviceAccountName" -}}
{{- $k := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- if $k.serviceAccount.create -}}
    {{ default (include "kube-state-metrics.fullname" .) ($k.serviceAccount.name | default "") }}-sa
{{- else -}}
    {{ default "default" ($k.serviceAccount.name | default "") }}
{{- end -}}
{{- end -}}

{{/*
Allow the release namespace to be overridden for multi-namespace deployments in combined charts
*/}}
{{- define "kube-state-metrics.namespace" -}}
  {{- $k := (index $.Values "kubeStateMetrics" | default dict) -}}
  {{- if $k.namespaceOverride -}}
    {{- $k.namespaceOverride -}}
  {{- else -}}
    {{- .Release.Namespace -}}
  {{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "kube-state-metrics.chart" -}}
{{- printf "%s-%s" "kube-state-metrics" .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Generate basic labels
*/}}
{{- define "kube-state-metrics.labels" }}
helm.sh/chart: {{ template "kube-state-metrics.chart" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/component: metrics
app.kubernetes.io/part-of: {{ template "kube-state-metrics.name" . }}
{{- include "kube-state-metrics.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
{{- $km := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- if $km.customLabels }}
{{ tpl (toYaml $km.customLabels) . }}
{{- end }}
{{- if $km.releaseLabel }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "kube-state-metrics.selectorLabels" }}
{{- $km := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- if $km.selectorOverride }}
{{ toYaml $km.selectorOverride }}
{{- else }}
app.kubernetes.io/name: {{ include "kube-state-metrics.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
{{- end }}

{{/* Sets default scrape limits for servicemonitor */}}
{{- define "servicemonitor.scrapeLimits" -}}
{{- with .sampleLimit }}
sampleLimit: {{ . }}
{{- end }}
{{- with .targetLimit }}
targetLimit: {{ . }}
{{- end }}
{{- with .labelLimit }}
labelLimit: {{ . }}
{{- end }}
{{- with .labelNameLengthLimit }}
labelNameLengthLimit: {{ . }}
{{- end }}
{{- with .labelValueLengthLimit }}
labelValueLengthLimit: {{ . }}
{{- end }}
{{- end -}}

{{/*
Formats imagePullSecrets. Input is (dict "Values" $.Values.kubeStateMetrics "imagePullSecrets" .{specific imagePullSecrets})
*/}}
{{- define "kube-state-metrics.imagePullSecrets" -}}
{{- $km := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- range (concat (($km.global | default dict).imagePullSecrets) .imagePullSecrets) }}
  {{- if eq (typeOf .) "map[string]interface {}" }}
- {{ toYaml . | trim }}
  {{- else }}
- name: {{ . }}
  {{- end }}
{{- end }}
{{- end -}}

{{/*
The image to use for kube-state-metrics
*/}}
{{- define "kube-state-metrics.image" -}}
{{- $km := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- if $km.image.sha }}
  {{- if ($km.global | default dict).imageRegistry }}
{{- printf "%s/%s:%s@%s" ($km.global | default dict).imageRegistry ($km.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.image.tag | default "")) ($km.image.sha | default "") }}
  {{- else }}
{{- printf "%s/%s:%s@%s" ($km.image.registry | default "") ($km.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.image.tag | default "")) ($km.image.sha | default "") }}
  {{- end }}
{{- else }}
  {{- if ($km.global | default dict).imageRegistry }}
{{- printf "%s/%s:%s" ($km.global | default dict).imageRegistry ($km.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.image.tag | default "")) }}
  {{- else }}
{{- printf "%s/%s:%s" ($km.image.registry | default "") ($km.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.image.tag | default "")) }}
  {{- end }}
{{- end }}
{{- end }}

{{/*
The image to use for kubeRBACProxy
*/}}
{{- define "kubeRBACProxy.image" -}}
{{- $km := (index $.Values "kubeStateMetrics" | default dict) -}}
{{- if $km.kubeRBACProxy.image.sha }}
  {{- if ($km.global | default dict).imageRegistry }}
{{- printf "%s/%s:%s@%s" ($km.global | default dict).imageRegistry ($km.kubeRBACProxy.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.kubeRBACProxy.image.tag | default "")) ($km.kubeRBACProxy.image.sha | default "") }}
  {{- else }}
{{- printf "%s/%s:%s@%s" ($km.kubeRBACProxy.image.registry | default "") ($km.kubeRBACProxy.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.kubeRBACProxy.image.tag | default "")) ($km.kubeRBACProxy.image.sha | default "") }}
  {{- end }}
{{- else }}
  {{- if ($km.global | default dict).imageRegistry }}
{{- printf "%s/%s:%s" ($km.global | default dict).imageRegistry ($km.kubeRBACProxy.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.kubeRBACProxy.image.tag | default "")) }}
  {{- else }}
{{- printf "%s/%s:%s" ($km.kubeRBACProxy.image.registry | default "") ($km.kubeRBACProxy.image.repository | default "") (default (printf "v%s" .Chart.AppVersion) ($km.kubeRBACProxy.image.tag | default "")) }}
  {{- end }}
{{- end }}
{{- end }}


{{/*
Generate basic services monitoring labels
*/}}
{{- define "servicesmonitoring.labels" -}}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
release: {{ .Release.Name }}
{{- end }}
