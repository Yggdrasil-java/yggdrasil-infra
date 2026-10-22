{{- define "yggdrasil.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "yggdrasil.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "yggdrasil.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
app.kubernetes.io/name: {{ include "yggdrasil.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "yggdrasil.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "yggdrasil.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{- define "yggdrasil.secretName" -}}
{{- printf "%s-runtime-secrets" (include "yggdrasil.fullname" .) }}
{{- end }}

{{- define "yggdrasil.otlpEndpoint" -}}
{{- if .Values.observability.otlpEndpoint }}
{{- .Values.observability.otlpEndpoint }}
{{- else if .Values.observability.lgtm.enabled }}
{{- printf "http://%s-lgtm:4318" (include "yggdrasil.fullname" .) }}
{{- else }}
{{- "" }}
{{- end }}
{{- end }}
