# How A Request Flows

You have met every control plane component on its own. Now watch them work together. This part follows one pod from `kubectl run` to a running container, and then shows what happens when one link of the chain is missing.

## Follow one pod

Create a pod in the namespace `bridge`:

```sh
kubectl -n bridge run probe --image=docker.io/library/nginx:1.30.8-alpine
```

```text
pod/probe created
```

The answer comes back at once, long before the container runs. `created` only means that the API server stored the pod. Everything else happens afterwards, in the background. List the events of the namespace to see each step:

```sh
kubectl -n bridge get events
```

```text
LAST SEEN   TYPE     REASON      OBJECT      MESSAGE
7s          Normal   Scheduled   pod/probe   Successfully assigned bridge/probe to astro-ats-165-playground-010-01-worker
7s          Normal   Pulling     pod/probe   Pulling image "docker.io/library/nginx:1.30.8-alpine"
1s          Normal   Pulled      pod/probe   Successfully pulled image "docker.io/library/nginx:1.30.8-alpine" in 5.728s (5.728s including waiting). Image size: 28761209 bytes.
1s          Normal   Created     pod/probe   Container created
1s          Normal   Started     pod/probe   Container started
```

If the image is already on the node, the `Pulled` line says so instead of showing a download time.

![Diagram: kubectl sends the pod to the API server; the API server stores it in etcd; the scheduler writes a node name; the kubelet on that node sees the pod and asks containerd to start the container](images/request-flow.svg)

Here is what happened, step by step, as the drawing shows:

1. **kubectl to the API server:** `kubectl` turned your command into a pod object and sent it with an HTTPS request. The API server checked who you are, whether you may create pods, and whether the pod is valid.
2. **API server to etcd:** the API server stored the pod in etcd, with an empty `nodeName`, and answered `created`.
3. **Scheduler:** the scheduler, which watches for pods without a node, filtered and scored the nodes and bound the pod to the worker. That is the `Scheduled` event, sent by `default-scheduler`.
4. **Kubelet:** the kubelet on the worker watches for pods bound to its own node. It saw `probe`.
5. **Container runtime:** the kubelet asked the container runtime, containerd, to pull the image and start the container. That gives the `Pulling`, `Pulled`, `Created` and `Started` events. The kubelet then reported the pod's status, `Running`, back to the API server.

Check the result:

```sh
kubectl -n bridge get pod probe -o wide
```

```text
NAME    READY   STATUS    RESTARTS   AGE    IP           NODE                                     NOMINATED NODE   READINESS GATES
probe   1/1     Running   0          3m9s   10.244.1.2   astro-ats-165-playground-010-01-worker   <none>           <none>
```

No component called another one directly. Each did one job, wrote the result to the API server, and the next component picked it up from there. This makes Kubernetes robust: if the scheduler is down for a minute, new pods just wait, and nothing breaks.

## When a link is missing

Now break the chain on purpose. Write a pod that asks for a scheduler that does not exist. Open `waiting.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: waiting
  namespace: bridge
spec:
  schedulerName: astro-scheduler
  containers:
  - name: nginx
    image: docker.io/library/nginx:1.30.8-alpine
```

Apply it and list the pods:

```sh
kubectl apply -f waiting.yaml
kubectl -n bridge get pods -o wide
```

```text
pod/waiting created
NAME      READY   STATUS    RESTARTS   AGE    IP           NODE                                     NOMINATED NODE   READINESS GATES
probe     1/1     Running   0          3m9s   10.244.1.2   astro-ats-165-playground-010-01-worker   <none>           <none>
waiting   0/1     Pending   0          3m2s   <none>       <none>                                   <none>           <none>
```

`waiting` stays `Pending` with no node. Look for its events:

```sh
kubectl -n bridge get events --field-selector involvedObject.name=waiting
```

```text
No resources found in bridge namespace.
```

There is not even a `FailedScheduling` event. The default scheduler ignores the pod because it is not addressed to it, and no `astro-scheduler` exists to pick it up. The API server stored the pod, but step 3 of the chain never happens.

You cannot fix this by editing the pod: `spec.schedulerName` cannot change after the pod is created. Delete the pod, remove the `schedulerName` line from the file, and apply it again:

```sh
kubectl -n bridge delete pod waiting
nano waiting.yaml
kubectl apply -f waiting.yaml
kubectl -n bridge get pod waiting -o jsonpath='{.spec.schedulerName}{"\n"}'
```

```text
pod "waiting" deleted from bridge namespace
pod/waiting created
default-scheduler
```

The API server filled in `default-scheduler`, and the pod is scheduled and starts in a few seconds.

## Clean up

```sh
kubectl -n bridge delete pod probe waiting
```

You have followed a request through the whole control plane. Next comes a graded lab, where you repair a pod that waits and read two settings from the control plane.

## Common pitfalls

> [!WARNING]
> - `pod/... created` only means "stored". Check `kubectl get pods` or the events to see whether the pod really runs.
> - A `Pending` pod without any event usually names a scheduler that does not run. A `Pending` pod with a `FailedScheduling` event was seen by the scheduler, and the message says why no node fits.
> - Most fields of a running pod cannot change. Delete and create the pod again, or better, run it from a Deployment.
