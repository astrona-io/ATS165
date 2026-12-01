# Playground Guide: Look Inside The Control Plane

This playground is a kind cluster with one control plane node and one worker node, and an empty namespace `bridge`. You look at the control plane and create every pod yourself while you read the module.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-165-playground-010-01)"
test "$(kubectl config current-context)" = "kind-astro-ats-165-playground-010-01" || exit 1
```

## The components

```sh
kubectl -n kube-system get pods -o wide
kubectl cluster-info
kubectl get --raw='/readyz'; echo
kubectl -n kube-system get pods -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}{"\n"}'
kubectl -n kube-system get leases
```

## Follow a pod

```sh
kubectl -n bridge run probe --image=docker.io/library/nginx:1.30.8-alpine
kubectl -n bridge get events
kubectl -n bridge get pod probe -o wide
```

## A pod nobody schedules

Write `waiting.yaml` with `schedulerName: astro-scheduler`, apply it, and see it stay `Pending`. Delete it, remove the `schedulerName` line and apply it again.

## Clean up

```sh
kubectl -n bridge delete pod probe waiting
```

The summary page of the module removes the playground.
