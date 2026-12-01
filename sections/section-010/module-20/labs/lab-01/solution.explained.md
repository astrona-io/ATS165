---
title: Why Each Step Works
order: 1
summary: How the scheduler retries the pod, what cordon changes on the node, and where the reported values come from.
---

# Why Each Step Works

This page explains what each step of the solution changes in the cluster. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why a label is enough

A `nodeSelector` is a filter in the scheduler: only nodes with every listed label pass. The control plane node also has a taint that `scout` does not tolerate, so the worker is the only possible node. After `kubectl label node`, the scheduler sees the change, retries the `Pending` pod and binds it to the worker. The pod's spec never changes, which is why the task forbids recreating it: the `nodeSelector` is fixed after the pod is created.

## Why the order matters

`kubectl cordon` sets `spec.unschedulable: true` on the node and adds the taint `node.kubernetes.io/unschedulable:NoSchedule`. The scheduler then places no new pods there, but pods that already run are not touched. If you cordon before the pod is scheduled, `scout` has no node left and stays `Pending`; uncordon, wait for the pod, and cordon again. The `worker-cordoned` check reads `spec.unschedulable` and also wants `scout` to run.

## Where the reported values come from

The kubelet reports `status.nodeInfo` when it registers the node: the kubelet version, the runtime name and version, the operating system and the kernel. The `report-written` check compares your values with these live fields, so the runtime must include the `containerd://` part.
