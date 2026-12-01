---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## scout stays Pending after the label

Check the worker: if `kubectl get nodes` shows `SchedulingDisabled`, you cordoned it first. Run `kubectl uncordon astro-ats-165-lab-010-02-01-worker`, wait until `scout` runs, and cordon again. Also check the label value with `kubectl get nodes -L tier`: it must be exactly `edge`.

## The label is on the control plane node

The control plane node has a taint, so `scout` does not run there even with the label. Remove it with `kubectl label node <control-plane-node> tier-` and label `astro-ats-165-lab-010-02-01-worker`.

## The pod was deleted

`scout` has no controller, so nothing recreates it. Restart the lab to get it back; the task asks you not to recreate the pod.

## `report-written` stays red

The values must match `status.nodeInfo` exactly: `runtime` is `containerd://2.2.0` with the prefix, and `kubelet` is `v1.35.0` with the `v`. Delete the ConfigMap and create it again in `starfleet-165-010-02-01`.
