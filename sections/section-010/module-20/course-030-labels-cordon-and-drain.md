# Labels, Cordon And Drain

Most of the time, the scheduler decides where a pod runs, and that is fine. Sometimes you need a say: a pod needs a node with a special disk, or a node needs maintenance and should take no new work. This part shows the simplest tools for both: node labels with a `nodeSelector`, and cordon.

## A pod that asks for a label

Every node has labels, key-value pairs such as `kubernetes.io/os=linux`. A pod can ask for nodes with a given label in `spec.nodeSelector`. Open `scout.yaml` in `nano` and add this:

```yaml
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
```

Apply it and look at the pod:

```sh
kubectl apply -f scout.yaml
kubectl -n starfleet get pods
```

```text
pod/scout created
NAME    READY   STATUS    RESTARTS   AGE
scout   0/1     Pending   0          4s
```

The pod stays `Pending`. The events say why:

```sh
kubectl -n starfleet describe pod scout
```

```text
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  4s    default-scheduler  0/2 nodes are available: 1 node(s) didn't match Pod's node affinity/selector, 1 node(s) had untolerated taint(s). no new claims to deallocate, preemption: 0/2 nodes are available: 2 Preemption is not helpful for scheduling.
```

The output is shortened to the events. This time the scheduler did try, unlike the pod with an unknown scheduler in the last module. It filtered out both nodes: the worker has no label `tier=edge`, and the control plane node has a taint.

## Label the node

Give the worker the label the pod asks for:

```sh
kubectl label node astro-ats-165-playground-010-02-worker tier=edge
kubectl get nodes -L tier
```

```text
node/astro-ats-165-playground-010-02-worker labeled
NAME                                            STATUS   ROLES           AGE     VERSION   TIER
astro-ats-165-playground-010-02-control-plane   Ready    control-plane   3m3s    v1.35.0
astro-ats-165-playground-010-02-worker          Ready    <none>          2m47s   v1.35.0   edge
```

`-L tier` adds a column with the value of the label. The scheduler retries `Pending` pods when the cluster changes, so `scout` starts within seconds:

```sh
kubectl -n starfleet get pods -o wide
```

```text
NAME    READY   STATUS    RESTARTS   AGE   IP           NODE                                     NOMINATED NODE   READINESS GATES
scout   1/1     Running   0          8s    10.244.1.3   astro-ats-165-playground-010-02-worker   <none>           <none>
```

`nodeSelector` is the simplest way to steer pods. Node affinity and taints with tolerations do the same job with more options; you meet them later in the track. To remove a label, put a minus after the key: `kubectl label node astro-ats-165-playground-010-02-worker tier-`.

## Cordon: no new pods

Before you work on a node, for example to update its operating system, you stop new pods from landing there. `kubectl cordon` marks the node as unschedulable:

```sh
kubectl cordon astro-ats-165-playground-010-02-worker
kubectl get nodes
```

```text
node/astro-ats-165-playground-010-02-worker cordoned
NAME                                            STATUS                     ROLES           AGE     VERSION
astro-ats-165-playground-010-02-control-plane   Ready                      control-plane   3m3s    v1.35.0
astro-ats-165-playground-010-02-worker          Ready,SchedulingDisabled   <none>          2m47s   v1.35.0
```

`SchedulingDisabled` tells you the node is cordoned. Under the hood, cordon sets `spec.unschedulable: true`, and the node gets the taint `node.kubernetes.io/unschedulable`. Start a second pod that wants the same label:

```sh
kubectl -n starfleet run probe --image=docker.io/library/nginx:1.30.8-alpine --overrides='{"spec":{"nodeSelector":{"tier":"edge"}}}'
kubectl -n starfleet get pods -o wide
```

```text
pod/probe created
NAME    READY   STATUS    RESTARTS   AGE   IP           NODE                                     NOMINATED NODE   READINESS GATES
probe   0/1     Pending   0          3s    <none>       <none>                                   <none>           <none>
scout   1/1     Running   0          11s   10.244.1.3   astro-ats-165-playground-010-02-worker   <none>           <none>
```

![Diagram: before cordon, new pods can land on the worker; after cordon the node shows Ready,SchedulingDisabled, the running pod scout stays and the new pod waits as Pending](images/cordon.svg)

As the drawing shows, cordon keeps what runs: `scout` is still `Running`. Only the new pod `probe` waits. Its event now says `1 node(s) were unschedulable`.

Uncordon the node, and the waiting pod is scheduled:

```sh
kubectl uncordon astro-ats-165-playground-010-02-worker
kubectl -n starfleet get pods -o wide
```

```text
node/astro-ats-165-playground-010-02-worker uncordoned
NAME    READY   STATUS    RESTARTS   AGE   IP           NODE                                     NOMINATED NODE   READINESS GATES
probe   1/1     Running   0          7s    10.244.1.4   astro-ats-165-playground-010-02-worker   <none>           <none>
scout   1/1     Running   0          15s   10.244.1.3   astro-ats-165-playground-010-02-worker   <none>           <none>
```

## Drain: empty the node

Cordon stops new pods. To also move the running ones away, an administrator drains the node: `kubectl drain <node> --ignore-daemonsets` first cordons it, then evicts its pods one by one. Pods that a controller owns come back on other nodes; DaemonSet pods are skipped, because they belong on every node. Your playground has only one worker, so a drain would leave the pods nowhere to go; you do not need to run it here.

## Clean up

```sh
kubectl -n starfleet delete pod scout probe
kubectl label node astro-ats-165-playground-010-02-worker tier-
```

Next comes a graded lab, where you place a waiting pod on the worker, take the worker out of service and report its runtime.

## Common pitfalls

> [!WARNING]
> - Cordon does not stop or move running pods. Use drain to empty a node.
> - A cordoned node stays cordoned after a reboot. Run `kubectl uncordon` when the work is done.
> - Label first, cordon second: a cordoned node accepts no new pods, even when the labels match.
