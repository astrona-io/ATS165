# Create A Multi-Node Cluster

`kind create cluster` alone creates a cluster with one node that is both control plane and worker. To get the shape of a real cluster, with separate worker nodes, you describe the cluster in a small configuration file.

## Write the configuration

Open `kind-first.yaml` in `nano` and add this:

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
- role: worker
```

`kind` and `apiVersion` say that this is a kind cluster configuration, in the same style as a Kubernetes manifest. `nodes` lists one entry per node: one `control-plane` and one `worker`. Add more `- role: worker` lines for more workers.

## Create the cluster

Name the cluster `first`, pin the node image of kind v0.31.0, and pass the configuration:

```sh
kind create cluster --name first \
  --image kindest/node:v1.35.0@sha256:452d707d4862f52530247495d180205e029056831160e22870e37e3f6c1ac31f \
  --config kind-first.yaml
```

```text
Creating cluster "first" ...
 ✓ Ensuring node image (kindest/node:v1.35.0) 🖼️
 ✓ Preparing nodes 📦 📦
 ✓ Writing configuration 📜
 ✓ Starting control-plane 🕹️
 ✓ Installing CNI 🔌
 ✓ Installing StorageClass 💾
 ✓ Joining worker nodes 🚜
Set kubectl context to "kind-first"
You can now use your cluster with:

kubectl cluster-info --context kind-first

Not sure what to do next? 😅  Check out https://kind.sigs.k8s.io/docs/user/quick-start/
```

The last line differs from run to run; kind picks a friendly closing message. The steps tell the story of the last part: kind finds the node image (already downloaded, so this is fast), starts one container per node, writes the kubeadm configuration, starts the control plane, installs its network plugin and a default StorageClass, and joins the worker.

## See the cluster from the Docker side

The nodes are containers:

```sh
kind get clusters
kind get nodes --name first
docker ps --format 'table {{.Names}}\t{{.Status}}'
```

```text
first
first-worker
first-control-plane
NAMES                 STATUS
first-worker          Up 40 seconds
first-control-plane   Up 40 seconds
```

Each container is named after its cluster and role. kind found them by their labels, so `kind get clusters` lists every kind cluster on the machine.

## See the cluster from the Kubernetes side

kind also wrote a kubeconfig entry for the new cluster to `~/.kube/config` and made it the current context. The context name is the cluster name with `kind-` in front:

```sh
kubectl config current-context
kubectl get nodes
```

```text
kind-first
NAME                  STATUS   ROLES           AGE   VERSION
first-control-plane   Ready    control-plane   26s   v1.35.0
first-worker          Ready    <none>          15s   v1.35.0
```

Right after creation, a node can show `NotReady` for a few seconds, until its network plugin has started. Run the command again after a moment. Look at the system pods:

```sh
kubectl -n kube-system get pods
```

```text
NAME                                          READY   STATUS    RESTARTS   AGE
coredns-7d764666f9-94z77                      1/1     Running   0          22s
coredns-7d764666f9-f9vnp                      1/1     Running   0          22s
etcd-first-control-plane                      1/1     Running   0          31s
kindnet-mhqdd                                 1/1     Running   0          21s
kindnet-wcfv9                                 1/1     Running   0          23s
kube-apiserver-first-control-plane            1/1     Running   0          30s
kube-controller-manager-first-control-plane   1/1     Running   0          30s
kube-proxy-2s6rq                              1/1     Running   0          23s
kube-proxy-cs8xd                              1/1     Running   0          21s
kube-scheduler-first-control-plane            1/1     Running   0          30s
```

These are the parts you met in this course: the four control plane pods on `first-control-plane`, one `kube-proxy` and one `kindnet` pod per node, and the cluster DNS server CoreDNS.

The cluster is yours: create a namespace in it.

```sh
kubectl create namespace first-test
```

```text
namespace/first-test created
```

## Delete the cluster

A kind cluster is cheap, so throw it away when you are done:

```sh
kind delete cluster --name first
```

```text
Deleting cluster "first" ...
Deleted nodes: ["first-worker" "first-control-plane"]
```

kind removes the containers and the cluster's entry in your kubeconfig. Without `--name`, kind acts on the cluster named `kind`, its default name.

Next comes a graded lab, where you install kind on a fresh machine and create a cluster of your own.

## Common pitfalls

> [!WARNING]
> - Without `--name`, kind uses the name `kind` for create and delete. Name your clusters, and pass the same name to every command.
> - Without `--image`, kind uses its default node image, which may be a different Kubernetes version than the one you meant.
> - `kubectl` talks to the current context. With several clusters, check `kubectl config current-context` or pass `--context kind-<name>`.
