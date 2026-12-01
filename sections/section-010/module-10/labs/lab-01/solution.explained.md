---
title: Why Each Step Works
order: 1
summary: Which control plane component ignores the pod, why it must be recreated, and where the reported values live.
---

# Why Each Step Works

This page explains what each step of the solution changes in the cluster. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why the pod waits without an event

Each scheduler only places pods whose `spec.schedulerName` names it. The kube-scheduler of this cluster calls itself `default-scheduler`, so it skips `waiting`. Because it never tries, it also writes no `FailedScheduling` event. The API server has stored the pod, but no component ever binds it to a node, so the kubelet never sees it.

## Why delete and apply

Almost all of a pod's `spec` is fixed after creation; only a few fields, such as the container image, may change. `kubectl apply` of the changed file on the existing pod fails with an error that the field is immutable. Deleting the pod and applying the file creates a new pod. When the field is missing, the API server sets the default value `default-scheduler`, and the kube-scheduler binds the pod at once. The `pod-scheduled` check reads that field, the node name and the Ready condition.

## Where the reported values live

The control plane runs as static pods, so their full specs are visible in `kube-system`. The etcd version is part of the container image tag. The service CIDR is a flag of the API server; it is the address block for the virtual IPs of Services. The `report-written` check compares your values with the live pods, so a value copied from another cluster or typed with a missing part fails.
