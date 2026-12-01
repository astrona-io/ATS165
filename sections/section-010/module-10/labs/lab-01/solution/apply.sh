#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-165-lab-010-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl -n bridge-165-010-01-01 delete pod waiting --ignore-not-found --wait=true
kubectl apply -f "$solution_directory/waiting.yaml"
etcd_image=$(kubectl -n kube-system get pods -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}')
cidr=$(kubectl -n kube-system get pods -l component=kube-apiserver -o jsonpath='{range .items[0].spec.containers[0].command[*]}{@}{"\n"}{end}' | sed -n 's/^--service-cluster-ip-range=//p')
kubectl -n bridge-165-010-01-01 create configmap control-plane-report --from-literal=etcd-image="$etcd_image" --from-literal=service-cidr="$cidr" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n bridge-165-010-01-01 wait --for=condition=Ready pod/waiting --timeout=180s
