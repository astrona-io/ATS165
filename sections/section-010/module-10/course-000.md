# The Control Plane

You already know that controllers keep the desired state of a cluster. But where do they run, where is the desired state stored, and who decides on which node a new pod starts? Those jobs belong to the control plane, the brain of every Kubernetes cluster.

This module opens the control plane of your playground. You meet its four parts, see where each one runs, and follow a single pod from your `kubectl` command to a running container.

**KCNA link:** Kubernetes Fundamentals — Kubernetes Core Concepts

## What you will learn

After this module, you can:

- name the four control plane components and say what each one does;
- explain why the API server is the only component that talks to etcd;
- read the settings of the API server and etcd from their pods;
- explain how the scheduler picks a node and how leases keep a single active scheduler and controller manager;
- follow a pod from `kubectl run` through the API server, etcd, the scheduler and the kubelet.

## How the module is laid out

**The API Server And etcd** shows the front door of the cluster and the database behind it. **The Scheduler And The Controller Manager** shows the two components that make decisions, and how they avoid making them twice. **How A Request Flows** follows one pod through every component. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You should know what a controller and the reconcile loop are, from [Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164). The control plane components are long-running programs, like the processes and services in [Linux Fundamentals: Processes And Services](https://github.com/astrona-io/ATS152). They listen on network ports, which [Networking Fundamentals: Ports, TCP And UDP](https://github.com/astrona-io/ATS156) explains, and the API server speaks HTTP, from [Networking Fundamentals: HTTP, Load Balancing And Troubleshooting](https://github.com/astrona-io/ATS159).

## Your playground

Your playground is a kind cluster with one control plane node and one worker node, and an empty namespace called `bridge`. `kubectl` in the playground terminal already talks to this cluster.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
