# Playground Guide: Nodes, Labels And Cordon

This playground is a kind cluster with one control plane node and one worker node, and an empty namespace `starfleet`. You look at the nodes and create every pod yourself while you read the module.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-165-playground-010-02)"
test "$(kubectl config current-context)" = "kind-astro-ats-165-playground-010-02" || exit 1
```

## Look at the nodes

```sh
kubectl get nodes -o wide
kubectl describe node astro-ats-165-playground-010-02-worker
kubectl -n kube-system get pods -o wide -l k8s-app=kube-proxy
kubectl -n kube-node-lease get leases
```

## Steer a pod and cordon the node

Write `scout.yaml` with `nodeSelector: {tier: edge}`, apply it, and see it wait. Then:

```sh
kubectl label node astro-ats-165-playground-010-02-worker tier=edge
kubectl cordon astro-ats-165-playground-010-02-worker
kubectl uncordon astro-ats-165-playground-010-02-worker
```

## Clean up

```sh
kubectl -n starfleet delete pod scout probe
kubectl label node astro-ats-165-playground-010-02-worker tier-
```

The summary page of the module removes the playground.
