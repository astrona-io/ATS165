# Nodes, The Kubelet And The Container Runtime

The control plane decides; the nodes do the work. Every container you run in Kubernetes runs on a node, started by a small agent that lives on that node. When a node is slow, full or gone, your pods feel it first.

This module looks at a worker node from the inside: the kubelet that runs the pods, the container runtime that runs the containers, and kube-proxy, which helps traffic reach them. You read a node's health, steer a pod to a node with a label, and take a node out of service without stopping what runs on it.

**KCNA link:** Kubernetes Fundamentals — Kubernetes Core Concepts; Kubernetes Fundamentals — Containerization

## What you will learn

After this module, you can:

- name the three Kubernetes parts on every node and say what each one does;
- explain how the kubelet uses the Container Runtime Interface to start containers;
- read a node's conditions, capacity, allocatable resources and heartbeat lease;
- label a node and send a pod to it with a `nodeSelector`;
- cordon and uncordon a node, and explain what drain adds.

## How the module is laid out

**What Runs On A Node** introduces the kubelet, the container runtime and kube-proxy. **Node Status And Heartbeats** reads the health and the size of a node, and shows how the control plane notices a node that stops answering. **Labels, Cordon And Drain** steers pods to a node and takes a node out of service. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You should know the control plane components and how a pod is scheduled, from The Control Plane. You started and listed containers in [Docker Fundamentals: Container Basics](https://github.com/astrona-io/ATS136), and pulled images from registries in [Docker Fundamentals: Images And Registries](https://github.com/astrona-io/ATS137). You met containerd, the runtime underneath Docker, in [Podman Fundamentals: Meet Podman](https://github.com/astrona-io/ATS142). The kubelet is a systemd service, like those in [Linux Fundamentals: Processes And Services](https://github.com/astrona-io/ATS152), and each node gets its own block of pod addresses, a subnet as in [Networking Fundamentals: IP Addresses And Subnets](https://github.com/astrona-io/ATS155).

## Your playground

Your playground is a kind cluster with one control plane node and one worker node, and an empty namespace called `starfleet`. `kubectl` in the playground terminal already talks to this cluster.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
