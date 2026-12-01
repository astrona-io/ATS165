# What kind Is

A real Kubernetes cluster needs several machines: one or more for the control plane and some workers. For learning, testing and CI pipelines, that is a lot of hardware. kind solves this by faking the machines: each node is a container, and the containers run on one Docker Engine.

## The layers

![Diagram: an Ubuntu machine runs Docker Engine; Docker runs two containers, first-control-plane with the API server, etcd and the scheduler, and first-worker with your pods and kube-proxy; each container runs systemd, a kubelet and containerd, and both come from the image kindest/node:v1.35.0](images/kind-layers.svg)

From the bottom up:

- **The machine:** your playground VM, an Ubuntu Linux machine.
- **Docker Engine:** it runs containers on that machine. kind talks to it with the `docker` command, so the user who runs kind must be able to use Docker.
- **Node containers:** one container per Kubernetes node. Each one starts from the node image `kindest/node`, which holds a small Debian system with systemd, a kubelet, containerd and the Kubernetes tools. Inside, the container behaves like a server: systemd starts the kubelet, just as on the nodes you looked at in the last module.
- **Kubernetes:** kind uses `kubeadm`, the standard installer of Kubernetes, inside the first node to start the control plane as static pods, and to join the worker to it.
- **Your pods:** the kubelet in each node container asks containerd in the same container to run them. These are containers inside a container.

The version of the node image sets the version of Kubernetes. `kindest/node:v1.35.0` gives Kubernetes v1.35.0. Each kind release names the node images it was built and tested with, each with a digest, so you can pin the exact image.

## What kind is for

kind starts a cluster in about a minute, and removes it again in seconds. Every cluster is independent, so you can run several side by side. That makes it a good fit for:

- **learning:** every playground and lab of this track is a kind cluster;
- **testing:** CI pipelines create a fresh cluster for every test run, including the tests of Kubernetes itself, which is why kind was made;
- **development:** try a manifest or a Helm chart on your own machine before it goes to a shared cluster.

kind is not meant for production. All nodes share one machine, so the cluster survives no hardware failure, and the nodes are not built for real traffic. Other tools fill the same space: minikube runs a local cluster in a VM or a container, and k3d runs the small distribution k3s in Docker.

The next part installs kind on your playground.

## Common pitfalls

> [!WARNING]
> - kind needs a container engine. Without Docker (or Podman), `kind create cluster` fails at once.
> - A kind cluster lives only as long as its containers. Delete the containers and the cluster is gone.
> - The kind version and the node image belong together. A node image that a kind release does not list may not start.
