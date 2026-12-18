{{/* 리소스 이름: fullnameOverride → 차트 이름 */}}
{{- define "todo-app.fullname" -}}
{{- default .Chart.Name .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* selector 라벨 (Deployment selector 불변성 유지) */}}
{{- define "todo-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "todo-app.fullname" . }}
{{- end -}}

{{/* 공통 메타데이터 라벨 (모든 리소스 및 Pod 템플릿에 student-id 부착) */}}
{{- define "todo-app.labels" -}}
{{ include "todo-app.selectorLabels" . }}
{{- with .Values.studentId }}
student-id: {{ . | toString | quote }}
{{- end }}
{{- with .Values.environment }}
app.kubernetes.io/environment: {{ . }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{/* 이미지: 태그가 비었거나 latest 면 렌더링 단계에서 실패 */}}
{{- define "todo-app.image" -}}
{{- $tag := required "image.tag 를 values-<env>.yaml 에 Digest 고정 형식으로 지정하세요" .Values.image.tag -}}
{{- if eq (toString $tag) "latest" -}}
{{- fail "image.tag 에 latest 는 쓸 수 없습니다 — 불변 태그 또는 Digest 를 쓰세요" -}}
{{- end -}}
{{- if hasPrefix "@" (toString $tag) -}}
{{- printf "%s%s" .Values.image.repository (toString $tag) -}}
{{- else -}}
{{- printf "%s:%s" .Values.image.repository (toString $tag) -}}
{{- end -}}
{{- end -}}
