# Kubernetes Architecture

A Kubernetes cluster looks like one big computer from the outside: you send it a manifest, and your application runs somewhere. Inside, it is a team of programs on several machines, each with one clear job. This section opens the cluster and shows who does what, and then lets you build a cluster yourself.

The section starts with the control plane, the part that makes the decisions. You meet the API server, etcd, the scheduler and the controller manager, find them running in your playground, and follow a single pod from your `kubectl` command to a running container.

Next, you look at the nodes, where the work happens. Every node runs a kubelet, a container runtime and kube-proxy. You read a node's health and heartbeat, send a pod to a node with a label, and take a node out of service without stopping what runs on it.

Last, you create your own cluster from nothing. On a fresh Ubuntu machine, you download kind, check that the download is genuine, install it, and start a cluster with a control plane node and a worker node.

## What you will learn

When you finish this section, you will be able to:

- Name the control plane components, say what each one does, and find them in a running cluster.
- Follow a request from `kubectl` through the API server, etcd, the scheduler and the kubelet to a running container.
- Explain static pods and how leases keep one active copy of a component.
- Name the Kubernetes parts on every node and explain the Container Runtime Interface.
- Read a node's conditions, resources and heartbeat, steer a pod with a `nodeSelector`, and cordon a node.
- Install a pinned kind release after verifying its checksum, and create, use and delete a multi-node cluster.
