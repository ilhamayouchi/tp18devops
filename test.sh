#!/usr/bin/env bash
set -euo pipefail
k() { kubectl -n tp18 "$@"; }
d=deployment/spring-boot-demo
mkdir -p captures
snapshot() {
  k rollout status "$d" --timeout=240s
  pod=$(k get pods -l app=spring-boot-demo -o json | jq -er '[.items[]|select(.metadata.deletionTimestamp==null and .status.containerStatuses[0].ready==true)] | last.metadata.name')
  k get pod "$pod" -o jsonpath='{.status.containerStatuses[0].imageID}' > "captures/$1.id"
  kubectl -n tp18 port-forward "pod/$pod" 18080:8080 >/tmp/tp18-port.log 2>&1 &
  pid=$!
  curl -fsS --retry 10 --retry-all-errors --retry-delay 1 http://127.0.0.1:18080/hello > "captures/$1.json"
  jq -e --arg msg "$2" --arg env "$3" 'select(.message==$msg and .environment==$env and .database=="demo" and .source=="/config/application.properties" and length==4)' "captures/$1.json"
  google-chrome --headless --no-sandbox --window-size=1200,210 --screenshot="captures/$1.png" http://127.0.0.1:18080/hello
  kill "$pid"
  wait "$pid" || true
}
k get configmap app-config app-config-file app-properties
k get secret -o name
k exec "$d" -- ls /config
k patch "$d" --type=json -p='[{"op":"remove","path":"/spec/template/spec/containers/0/envFrom"}]'
snapshot fichier 'Bonjour depuis fichier ConfigMap!' production
k apply -f deployment.yaml
snapshot avant 'Bonjour depuis ConfigMap YAML!' staging
initial=$pod
k patch configmap app-config-file --type=merge -p='{"data":{"app.message":"Bonjour sans reconstruction!"}}'
snapshot attente 'Bonjour depuis ConfigMap YAML!' staging
test "$initial" = "$pod"
k rollout restart "$d"
snapshot apres 'Bonjour sans reconstruction!' staging
test "$initial" != "$pod"
test -s captures/avant.id
cmp captures/avant.id captures/apres.id
echo "Même image, nouveau Pod : $initial -> $pod"
k get pods,svc

