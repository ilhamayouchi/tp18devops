#!/usr/bin/env bash
set -euo pipefail
kubectl create namespace tp18
k() { kubectl -n tp18 "$@"; }
k create configmap app-config --from-literal='app.message=Bonjour depuis ConfigMap!' --from-literal=app.environment=dev
k apply -f configmap-app.yaml
k create configmap app-properties --from-file=application.properties=app-properties.properties
credentials() {
  printf 'username=dbuser\npassword=%s\n' "$(openssl rand -hex 24)"
}
credentials | k create secret generic db-credentials --from-env-file=/dev/stdin
credentials | k create secret generic db-credentials-yaml --from-env-file=/dev/stdin --dry-run=client -o yaml | k create -f -
openssl rand -hex 32 | tr -d '\n' | k create secret generic mysql-root --from-file=password=/dev/stdin
k get secrets -o name
k apply -f mysql.yaml
k rollout status deployment/mysql --timeout=300s
k apply -f deployment.yaml
k rollout status deployment/spring-boot-demo --timeout=240s
