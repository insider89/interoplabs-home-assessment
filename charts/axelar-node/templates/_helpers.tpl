{{/*
Expand the name of the chart.
*/}}
{{- define "axelar-node.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "axelar-node.fullname" -}}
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

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "axelar-node.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "axelar-node.labels" -}}
helm.sh/chart: {{ include "axelar-node.chart" . }}
{{ include "axelar-node.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- if .Values.commonLabels }}
{{ toYaml .Values.commonLabels }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "axelar-node.selectorLabels" -}}
app.kubernetes.io/name: {{ include "axelar-node.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "axelar-node.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "axelar-node.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Return the proper Axelar Node image name
*/}}
{{- define "axelar-node.image" -}}
{{- include "common.images.image" (dict "imageRoot" .Values.image "global" .Values.global) }}
{{- end }}

{{/*
Return the proper Alpine image name for volume permissions
*/}}
{{- define "axelar-node.volumePermissions.image" -}}
{{- include "common.images.image" (dict "imageRoot" .Values.volumePermissions.image "global" .Values.global) }}
{{- end }}

{{/*
Return the proper Docker Image Registry Secret Names
*/}}
{{- define "axelar-node.imagePullSecrets" -}}
{{- include "common.images.pullSecrets" (dict "images" (list .Values.image .Values.volumePermissions.image) "global" .Values.global) }}
{{- end }}

{{/*
Create the name of the Secret to use for keys
*/}}
{{- define "axelar-node.secretName" -}}
{{- printf "%s-keys" (include "axelar-node.fullname" .) }}
{{- end }}

{{/*
Return the Axelar Node configuration configmap
*/}}
{{- define "axelar-node.configMapName" -}}
{{- if .Values.existingConfigmap -}}
    {{- printf "%s" (tpl .Values.existingConfigmap $) -}}
{{- else -}}
    {{- printf "%s" (include "axelar-node.fullname" .) -}}
{{- end -}}
{{- end -}}

{{/*
Return true if cert-manager required annotations for TLS signed certificates are set in the Ingress annotations
Ref: https://cert-manager.io/docs/
*/}}
{{- define "axelar-node.ingress.certManagerRequest" -}}
{{ if or (hasKey . "cert-manager.io/cluster-issuer") (hasKey . "cert-manager.io/issuer") }}
    {{- true -}}
{{ end }}
{{- end -}}

{{/*
Compile all warnings into a single message.
*/}}
{{- define "axelar-node.validateValues" -}}
{{- $messages := list -}}
{{- $messages := append $messages (include "axelar-node.validateValues.network" .) -}}
{{- $messages := append $messages (include "axelar-node.validateValues.persistence" .) -}}
{{- $messages := without $messages "" -}}
{{- $message := join "\n" $messages -}}

{{- if $message -}}
{{-   printf "\nVALUES VALIDATION:\n%s" $message -}}
{{- end -}}
{{- end -}}

{{/*
Validate values of Axelar Node - Network configuration
*/}}
{{- define "axelar-node.validateValues.network" -}}
{{- if not (or (eq .Values.config.network "mainnet") (eq .Values.config.network "testnet")) -}}
axelar-node: config.network
    Invalid network specified. Valid values are "mainnet" or "testnet".
    Please set a valid network (--set config.network="testnet")
{{- end -}}
{{- end -}}

{{/*
Validate values of Axelar Node - Persistence
*/}}
{{- define "axelar-node.validateValues.persistence" -}}
{{- if and .Values.persistence.enabled (not .Values.persistence.size) -}}
axelar-node: persistence.size
    A size must be provided when persistence is enabled.
    Please set a valid size (--set persistence.size="500Gi")
{{- end -}}
{{- end -}}

{{/*
Get the password secret.
*/}}
{{- define "axelar-node.secretPasswordName" -}}
{{- if .Values.existingSecret -}}
{{- printf "%s" .Values.existingSecret -}}
{{- else -}}
{{- printf "%s" (include "axelar-node.fullname" .) -}}
{{- end -}}
{{- end -}}

{{/*
Return true if a secret object should be created for Axelar Node
*/}}
{{- define "axelar-node.createSecret" -}}
{{- if not .Values.existingSecret }}
    {{- true -}}
{{- end -}}
{{- end -}}

{{/*
Get the ConfigMap name.
*/}}
{{- define "axelar-node.configmapName" -}}
{{- if .Values.existingConfigmap -}}
{{- printf "%s" .Values.existingConfigmap -}}
{{- else -}}
{{- printf "%s" (include "axelar-node.fullname" .) -}}
{{- end -}}
{{- end -}}

{{/*
Return true if a configmap object should be created for Axelar Node
*/}}
{{- define "axelar-node.createConfigmap" -}}
{{- if not .Values.existingConfigmap }}
    {{- true -}}
{{- end -}}
{{- end -}}

{{/*
Renders a value that contains template perhaps with scope if the scope is present.
*/}}
{{- define "axelar-node.tplvalues.render" -}}
{{- $value := typeIs "string" .value | ternary .value (.value | toYaml) }}
{{- if contains "{{" (toString $value) }}
  {{- if .scope }}
      {{- tpl (toString $value) .scope }}
  {{- else }}
    {{- tpl (toString $value) . }}
  {{- end }}
{{- else }}
    {{- $value }}
{{- end }}
{{- end -}}

{{/*
Return the appropriate apiVersion for PodDisruptionBudget.
*/}}
{{- define "axelar-node.pdb.apiVersion" -}}
{{- if and (.Capabilities.APIVersions.Has "policy/v1") (semverCompare ">=1.21-0" .Capabilities.KubeVersion.Version) -}}
{{- print "policy/v1" -}}
{{- else -}}
{{- print "policy/v1beta1" -}}
{{- end -}}
{{- end -}}

{{/*
Return the appropriate apiVersion for NetworkPolicy.
*/}}
{{- define "axelar-node.networkPolicy.apiVersion" -}}
{{- if semverCompare ">=1.11-0" .Capabilities.KubeVersion.Version -}}
{{- print "networking.k8s.io/v1" -}}
{{- else -}}
{{- print "extensions/v1beta1" -}}
{{- end -}}
{{- end -}}

{{/*
Return the home directory path
*/}}
{{- define "axelar-node.homePath" -}}
{{- if eq .Values.config.network "mainnet" -}}
{{- printf "%s/.axelar" .Values.persistence.mountPath -}}
{{- else -}}
{{- printf "%s/.axelar_testnet" .Values.persistence.mountPath -}}
{{- end -}}
{{- end -}}

{{/*
Common namespace helper
*/}}
{{- define "common.names.namespace" -}}
{{- default .Release.Namespace .Values.namespaceOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common template values render helper
*/}}
{{- define "common.tplvalues.render" -}}
{{- $value := typeIs "string" .value | ternary .value (.value | toYaml) }}
{{- if contains "{{" (toString $value) }}
  {{- if .scope }}
      {{- tpl (toString $value) .scope }}
  {{- else }}
    {{- tpl (toString $value) . }}
  {{- end }}
{{- else }}
    {{- $value }}
{{- end }}
{{- end -}}

{{/*
Merge template values
*/}}
{{- define "common.tplvalues.merge" -}}
{{- $dst := dict -}}
{{- range .values -}}
  {{- if . -}}
    {{- $dst = merge $dst . -}}
  {{- end -}}
{{- end -}}
{{- $dst | toYaml -}}
{{- end -}}

{{/*
Common image helper functions
*/}}
{{- define "common.images.image" -}}
{{- $registryName := .imageRoot.registry -}}
{{- $repositoryName := .imageRoot.repository -}}
{{- $separator := ":" -}}
{{- $termination := .imageRoot.tag | toString -}}
{{- if .global }}
    {{- if .global.imageRegistry }}
     {{- $registryName = .global.imageRegistry -}}
    {{- end -}}
{{- end -}}
{{- if .imageRoot.digest }}
    {{- $separator = "@" -}}
    {{- $termination = .imageRoot.digest | toString -}}
{{- end -}}
{{- if $registryName }}
    {{- printf "%s/%s%s%s" $registryName $repositoryName $separator $termination -}}
{{- else -}}
    {{- printf "%s%s%s"  $repositoryName $separator $termination -}}
{{- end -}}
{{- end -}}

{{- define "common.images.pullSecrets" -}}
  {{- $pullSecrets := list }}

  {{- if .global }}
    {{- range .global.imagePullSecrets -}}
      {{- $pullSecrets = append $pullSecrets . -}}
    {{- end -}}
  {{- end -}}

  {{- range .images -}}
    {{- range .pullSecrets -}}
      {{- $pullSecrets = append $pullSecrets . -}}
    {{- end -}}
  {{- end -}}

  {{- if (not (empty $pullSecrets)) }}
imagePullSecrets:
    {{- range $pullSecrets }}
  - name: {{ . }}
    {{- end }}
  {{- end }}
{{- end -}}

{{/*
Pod affinity helpers
*/}}
{{- define "common.affinities.pods" -}}
{{- end -}}

{{/*
Node affinity helpers  
*/}}
{{- define "common.affinities.nodes" -}}
{{- end -}}

{{/*
Rolling tag warning helper
*/}}
{{- define "common.warnings.rollingTag" -}}
{{- end -}}