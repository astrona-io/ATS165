# What Runs On A Node

A node is a machine, real or virtual, that runs pods. In your playground, each node is a container that kind started, but inside it looks like any Linux server. This part shows the three Kubernetes parts that every node runs, and how they work together.

## List the nodes

Start with the wide view of the nodes:

```sh
kubectl get nodes -o wide
```

```text
NAME                                            STATUS   ROLES           AGE     VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                         KERNEL-VERSION           CONTAINER-RUNTIME
astro-ats-165-playground-010-02-control-plane   Ready    control-plane   2m43s   v1.35.0   10.89.0.27    <none>        Debian GNU/Linux 12 (bookworm)   7.1.4-200.fc44.aarch64   containerd://2.2.0
astro-ats-165-playground-010-02-worker          Ready    <none>          2m27s   v1.35.0   10.89.0.28    <none>        Debian GNU/Linux 12 (bookworm)   7.1.4-200.fc44.aarch64   containerd://2.2.0
```

Each line is one node. The columns tell you a lot already:

- `STATUS`: `Ready` means the node's kubelet reports that it can run pods.
- `ROLES`: `control-plane` for the node that runs the control plane; `<none>` for a worker.
- `VERSION`: the version of the kubelet on the node, `v1.35.0`.
- `INTERNAL-IP`: the node's own address on the network between the nodes.
- `OS-IMAGE` and `KERNEL-VERSION`: the operating system. A kind node runs Debian; the kernel is the one of the machine underneath, so yours may differ.
- `CONTAINER-RUNTIME`: the program that runs the containers, here containerd 2.2.0.

![Diagram: a worker node runs the kubelet as a systemd service, containerd behind the Container Runtime Interface, and kube-proxy as a pod; the kubelet and kube-proxy talk to the API server](images/node-parts.svg)

The drawing shows the three parts. The next sections take them one by one.

## The kubelet

The kubelet is the Kubernetes agent on every node, the control plane node included. It is not a pod; it is a normal program that the operating system starts as a systemd service, before anything else of Kubernetes runs. Its jobs are:

- **Register the node:** when it starts, the kubelet creates the node object in the API server.
- **Run the pods of its node:** it watches the API server for pods with its node name in `spec.nodeName`, and makes the containers on the machine match them.
- **Report status:** it sends the state of each pod and of the node back to the API server, and runs the health checks of the containers.
- **Start static pods:** on the control plane node, it starts the control plane from files on disk, as you saw in the last module.

The kubelet itself does not know how to run a container. For that, it calls a container runtime.

## The container runtime and the CRI

A container runtime pulls images, unpacks them and runs containers. Kubernetes works with any runtime that speaks the Container Runtime Interface (CRI), a small API that the kubelet calls over a local socket. The two common CRI runtimes are containerd and CRI-O. Docker Engine itself does not speak CRI; Kubernetes stopped supporting it directly in version 1.24, and clusters use containerd, which Docker also uses underneath.

Ask the API server which runtime and kubelet version the worker reports:

```sh
kubectl get node astro-ats-165-playground-010-02-worker \
  -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}{"\n"}{.status.nodeInfo.kubeletVersion}{"\n"}'
```

```text
containerd://2.2.0
v1.35.0
```

The part before `://` is the runtime's name, the part after it is its version. Images work the same with every CRI runtime, because they follow the OCI image standard: an image you built with Docker or Podman runs unchanged on a node with containerd.

When you ran `probe` in the last module, the kubelet on the worker asked containerd over the CRI to pull `docker.io/library/nginx:1.30.8-alpine`, to create a sandbox for the pod with its own network address, and to start the container in it. That gave the `Pulling`, `Pulled`, `Created` and `Started` events.

## kube-proxy

kube-proxy makes Services work. A Service gives a group of pods one stable virtual IP address; kube-proxy watches the Services and their pods in the API server and writes network rules on its node, so that traffic to the virtual IP reaches one of the pods. You build Services later in the track.

Unlike the kubelet, kube-proxy runs as a pod, one on every node. List those pods with their nodes:

```sh
kubectl -n kube-system get pods -o wide -l k8s-app=kube-proxy
```

```text
NAME               READY   STATUS    RESTARTS   AGE     IP           NODE                                            NOMINATED NODE   READINESS GATES
kube-proxy-gx8hc   1/1     Running   0          2m33s   10.89.0.27   astro-ats-165-playground-010-02-control-plane   <none>           <none>
kube-proxy-xfsv2   1/1     Running   0          2m28s   10.89.0.28   astro-ats-165-playground-010-02-worker          <none>           <none>
```

One copy runs on each node. A DaemonSet keeps it that way: a DaemonSet is a controller that runs one pod on every node, and starts a new one when a node joins. List the DaemonSets of `kube-system`:

```sh
kubectl -n kube-system get daemonsets
```

```text
NAME         DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
kindnet      2         2         2       2            2           kubernetes.io/os=linux   2m36s
kube-proxy   2         2         2       2            2           kubernetes.io/os=linux   2m39s
```

`kindnet` is the network plugin of kind. It gives every pod an address and connects the pods of different nodes. Network plugins follow another interface, the Container Network Interface (CNI).

The next part looks at how a node reports its health, and what the control plane does when a node goes quiet.

## Common pitfalls

> [!WARNING]
> - The kubelet is a systemd service, not a pod. You cannot see or restart it with `kubectl`; on the node, use `systemctl status kubelet`.
> - Kubernetes does not need Docker Engine on the nodes. Images built with Docker run on containerd or CRI-O without change.
> - kube-proxy does not carry the traffic itself in the default mode. It writes rules into the node's kernel, and the kernel forwards the packets.
