#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-165-lab-010-02-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
# The worker is the node without the control-plane role (its name depends on the cluster name).
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
kubectl label node "$worker" tier=edge --overwrite
kubectl -n starfleet-165-010-02-01 wait --for=condition=Ready pod/scout --timeout=180s
kubectl cordon "$worker"
runtime=$(kubectl get node "$worker" -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}')
kubelet=$(kubectl get node "$worker" -o jsonpath='{.status.nodeInfo.kubeletVersion}')
kubectl -n starfleet-165-010-02-01 create configmap node-report --from-literal=runtime="$runtime" --from-literal=kubelet="$kubelet" --dry-run=client -o yaml | kubectl apply -f -
