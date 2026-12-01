#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-165-playground-010-02"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
work=$(mktemp -d); trap 'rm -rf "$work"; kubectl uncordon astro-ats-165-playground-010-02-worker >/dev/null 2>&1 || true' EXIT
kubectl get nodes -o wide | grep -q 'containerd://' || fail 'runtime column'
[ "$(kubectl get node astro-ats-165-playground-010-02-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}')" = v1.35.0 ] || fail 'kubelet version'
kubectl get node astro-ats-165-playground-010-02-worker -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}' | grep -q '^containerd://' || fail 'containerd'
[ "$(kubectl -n kube-system get pods -l k8s-app=kube-proxy --no-headers | wc -l | tr -d ' ')" = 2 ] || fail 'one kube-proxy per node'
kubectl -n kube-system get daemonsets kube-proxy kindnet >/dev/null || fail 'daemonsets'
kubectl describe node astro-ats-165-playground-010-02-worker | grep -q 'KubeletReady' || fail 'describe conditions'
kubectl describe node astro-ats-165-playground-010-02-worker | grep -q 'PodCIDR:' || fail 'describe pod CIDR'
kubectl -n kube-node-lease get lease astro-ats-165-playground-010-02-worker -o jsonpath='{.spec.holderIdentity}' | grep -qx astro-ats-165-playground-010-02-worker || fail 'node lease'
cat > "$work/scout.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: scout
  namespace: starfleet
spec:
  nodeSelector:
    tier: edge
  containers:
  - name: nginx
    image: docker.io/library/nginx:1.30.8-alpine
EOF
kubectl apply -f "$work/scout.yaml"
sleep 5
[ "$(kubectl -n starfleet get pod scout -o jsonpath='{.status.phase}')" = Pending ] || fail 'scout waits for the label'
kubectl -n starfleet describe pod scout | grep -q "didn't match Pod's node affinity/selector" || fail 'selector event'
kubectl label node astro-ats-165-playground-010-02-worker tier=edge
kubectl -n starfleet wait --for=condition=Ready pod/scout --timeout=180s
kubectl get nodes -L tier | grep -q edge || fail 'label column'
kubectl cordon astro-ats-165-playground-010-02-worker
kubectl get nodes | grep -q SchedulingDisabled || fail 'cordoned'
kubectl get node astro-ats-165-playground-010-02-worker -o jsonpath='{.spec.taints}' | grep -q node.kubernetes.io/unschedulable || fail 'unschedulable taint'
kubectl -n starfleet run probe --image=docker.io/library/nginx:1.30.8-alpine --overrides='{"spec":{"nodeSelector":{"tier":"edge"}}}'
sleep 5
[ "$(kubectl -n starfleet get pod probe -o jsonpath='{.status.phase}')" = Pending ] || fail 'probe waits on cordon'
[ "$(kubectl -n starfleet get pod scout -o jsonpath='{.status.phase}')" = Running ] || fail 'scout keeps running'
kubectl uncordon astro-ats-165-playground-010-02-worker
kubectl -n starfleet wait --for=condition=Ready pod/probe --timeout=180s
kubectl -n starfleet delete pod scout probe
kubectl label node astro-ats-165-playground-010-02-worker tier-
echo 'PASS: smoke'
