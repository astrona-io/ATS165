---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## kubectl apply fails with "field is immutable"

You applied the changed manifest while the old pod still existed. Delete the pod with `kubectl -n bridge-165-010-01-01 delete pod waiting` first, then apply the file again.

## `pod-scheduled` stays red after a new pod was created

Check `kubectl -n bridge-165-010-01-01 get pod waiting -o jsonpath='{.spec.schedulerName}'`. If it still prints `astro-scheduler`, the line is still in the file. If it prints `default-scheduler`, the pod may still be pulling or starting; wait a few seconds.

## `report-written` stays red

The values must match exactly. `etcd-image` is the full image with registry and tag, `registry.k8s.io/etcd:3.6.6-0`, not only `3.6.6-0`. `service-cidr` is only the value, `10.96.0.0/16`, without `--service-cluster-ip-range=`. Fix a value with `kubectl -n bridge-165-010-01-01 delete configmap control-plane-report` and create it again.

## The ConfigMap is in the wrong namespace

`kubectl create configmap` without `-n` writes to the namespace `default`. Create it in `bridge-165-010-01-01`.
