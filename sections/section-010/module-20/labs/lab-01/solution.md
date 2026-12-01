# Place A Pod And Take The Worker Out Of Service — Solution

You solve this lab with `kubectl`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: find out why the pod waits

```sh
kubectl -n starfleet-165-010-02-01 get pod scout -o jsonpath='{.spec.nodeSelector}{"\n"}'
kubectl -n starfleet-165-010-02-01 describe pod scout
kubectl get nodes --show-labels
```

The pod asks for `tier: edge`. The `FailedScheduling` event says that one node did not match the selector and the other has a taint. No node has the label.

## Step 2: label the worker (check `scout-running`)

```sh
kubectl label node astro-ats-165-lab-010-02-01-worker tier=edge
kubectl -n starfleet-165-010-02-01 wait --for=condition=Ready pod/scout --timeout=120s
kubectl -n starfleet-165-010-02-01 get pod scout -o wide
```

The scheduler retries the pod and binds it to the worker. `NODE` shows `astro-ats-165-lab-010-02-01-worker`.

## Step 3: cordon the worker (check `worker-cordoned`)

```sh
kubectl cordon astro-ats-165-lab-010-02-01-worker
kubectl get nodes
kubectl -n starfleet-165-010-02-01 get pod scout
```

The worker shows `Ready,SchedulingDisabled`, and `scout` is still `Running`. Cordon only stops new pods.

## Step 4: write the report (check `report-written`)

```sh
kubectl get node astro-ats-165-lab-010-02-01-worker \
  -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}{"\n"}{.status.nodeInfo.kubeletVersion}{"\n"}'
```

The output is `containerd://2.2.0` and `v1.35.0`. Create the ConfigMap with these two values:

```sh
kubectl -n starfleet-165-010-02-01 create configmap node-report \
  --from-literal=runtime=containerd://2.2.0 \
  --from-literal=kubelet=v1.35.0
```

## Check your work

```sh
astrona submit
```

Every check passes.
