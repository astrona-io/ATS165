# Schedule A Waiting Pod And Report The Control Plane — Solution

You solve this lab with `kubectl` and `nano`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: find out why the pod waits

```sh
kubectl -n bridge-165-010-01-01 get pod waiting -o wide
kubectl -n bridge-165-010-01-01 get pod waiting -o jsonpath='{.spec.schedulerName}{"\n"}'
kubectl -n bridge-165-010-01-01 get events
```

The pod is `Pending` with no node, it names `astro-scheduler`, and there are no events. No scheduler of that name runs, so nobody places the pod.

## Step 2: recreate the pod for the default scheduler (check `pod-scheduled`)

`spec.schedulerName` cannot change on an existing pod. Open the manifest and delete the line `schedulerName: astro-scheduler`:

```sh
nano ~/resources/waiting.yaml
```

Save with Ctrl+O and Enter, and leave with Ctrl+X. Delete the old pod, apply the file and wait for the new pod:

```sh
kubectl -n bridge-165-010-01-01 delete pod waiting
kubectl apply -f ~/resources/waiting.yaml
kubectl -n bridge-165-010-01-01 wait --for=condition=Ready pod/waiting --timeout=120s
kubectl -n bridge-165-010-01-01 get pod waiting -o jsonpath='{.spec.schedulerName}{"\n"}'
```

The last command prints `default-scheduler`: the API server filled it in.

## Step 3: read the control plane settings (check `report-written`)

Read the etcd image and the service CIDR from the control plane pods:

```sh
kubectl -n kube-system get pods -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}{"\n"}'
kubectl -n kube-system get pods -l component=kube-apiserver \
  -o jsonpath='{range .items[0].spec.containers[0].command[*]}{@}{"\n"}{end}' | grep service-cluster-ip-range
```

The first command prints `registry.k8s.io/etcd:3.6.6-0`, the second `--service-cluster-ip-range=10.96.0.0/16`. Create the ConfigMap with the two values:

```sh
kubectl -n bridge-165-010-01-01 create configmap control-plane-report \
  --from-literal=etcd-image=registry.k8s.io/etcd:3.6.6-0 \
  --from-literal=service-cidr=10.96.0.0/16
kubectl -n bridge-165-010-01-01 get configmap control-plane-report -o yaml
```

## Check your work

```sh
astrona submit
```

Every check passes.
