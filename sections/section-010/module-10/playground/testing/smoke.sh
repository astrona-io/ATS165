#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-165-playground-010-01"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
# grep -q quits at the first match; with pipefail that can kill the writer (SIGPIPE).
has() { grep "$@" >/dev/null; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
for component in etcd kube-apiserver kube-controller-manager kube-scheduler; do
  kubectl -n kube-system get pods -l component=$component --no-headers | has Running || fail "$component runs"
  [ "$(kubectl -n kube-system get pods -l component=$component -o 'jsonpath={.items[0].metadata.ownerReferences[0].kind}')" = Node ] || fail "$component is a static pod"
done
kubectl cluster-info | has 'control plane is running' || fail 'cluster-info'
[ "$(kubectl get --raw='/readyz')" = ok ] || fail 'readyz'
kubectl get --raw='/livez?verbose' | tail -1 | has 'livez check passed' || fail 'livez'
flags=$(kubectl -n kube-system get pods -l component=kube-apiserver -o jsonpath='{range .items[0].spec.containers[0].command[*]}{@}{"\n"}{end}')
for flag in --secure-port=6443 --etcd-servers=https://127.0.0.1:2379 --service-cluster-ip-range=10.96.0.0/16 --authorization-mode=Node,RBAC; do
  printf '%s\n' "$flags" | has -x -- "$flag" || fail "apiserver flag $flag"
done
kubectl -n kube-system get pods -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}' | has '^registry.k8s.io/etcd:3\.6\.' || fail 'etcd image'
kubectl get node astro-ats-165-playground-010-01-control-plane -o jsonpath='{.spec.taints}' | has node-role.kubernetes.io/control-plane || fail 'control plane taint'
kubectl -n kube-system get pods -l tier=control-plane -o 'custom-columns=NAME:.metadata.name,NODE:.spec.nodeName,OWNER:.metadata.ownerReferences[0].kind' | has Node || fail 'custom columns'
for lease in kube-scheduler kube-controller-manager; do
  kubectl -n kube-system get lease $lease -o jsonpath='{.spec.holderIdentity}' | has '^astro-ats-165-playground-010-01-control-plane_' || fail "$lease holder"
done
[ "$(kubectl -n kube-system get lease kube-scheduler -o jsonpath='{.spec.leaseDurationSeconds}')" = 15 ] || fail 'lease duration'
kubectl -n bridge run probe --image=docker.io/library/nginx:1.30.8-alpine | has 'pod/probe created' || fail 'run probe'
kubectl -n bridge wait --for=condition=Ready pod/probe --timeout=180s
[ "$(kubectl -n bridge get pod probe -o jsonpath='{.spec.nodeName}')" = astro-ats-165-playground-010-01-worker ] || fail 'probe on the worker'
kubectl -n bridge get events | has 'Successfully assigned bridge/probe' || fail 'scheduled event'
cat > "$work/waiting.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: waiting
  namespace: bridge
spec:
  schedulerName: astro-scheduler
  containers:
  - name: nginx
    image: docker.io/library/nginx:1.30.8-alpine
EOF
kubectl apply -f "$work/waiting.yaml"
sleep 5
[ "$(kubectl -n bridge get pod waiting -o jsonpath='{.status.phase}')" = Pending ] || fail 'waiting stays Pending'
[ -z "$(kubectl -n bridge get pod waiting -o jsonpath='{.spec.nodeName}')" ] || fail 'waiting has no node'
kubectl -n bridge get events --field-selector involvedObject.name=waiting 2>&1 | has 'No resources found' || fail 'waiting has no events'
kubectl -n bridge delete pod waiting
sed -i.bak '/schedulerName/d' "$work/waiting.yaml"
kubectl apply -f "$work/waiting.yaml"
[ "$(kubectl -n bridge get pod waiting -o jsonpath='{.spec.schedulerName}')" = default-scheduler ] || fail 'default scheduler filled in'
kubectl -n bridge wait --for=condition=Ready pod/waiting --timeout=180s
kubectl -n bridge delete pod probe waiting
echo 'PASS: smoke'
