# Create Your First Cluster With kind

So far a cluster was simply there when you started a playground. In this module you build one yourself, from nothing, on a fresh Linux machine. The tool is kind, short for Kubernetes IN Docker: it runs each Kubernetes node as a container, so a whole multi-node cluster fits on one laptop.

You download kind, check that the download is exactly the file its authors published, install it, and create a cluster with a control plane node and a worker node. Then you look at the cluster from both sides: as containers in Docker, and as nodes in Kubernetes.

**KCNA link:** Kubernetes Fundamentals — Kubernetes Core Concepts; Container Orchestration — Container Orchestration Fundamentals

## What you will learn

After this module, you can:

- explain how kind runs Kubernetes nodes as containers, and what it is good for;
- download a release binary and verify it against its published SHA-256 checksum;
- install a binary into `/usr/local/bin`;
- create, inspect and delete a multi-node kind cluster from a configuration file;
- connect `kubectl` to the new cluster through its context.

## How the module is laid out

**What kind Is** shows the layers of a kind cluster, from the Linux machine to your pods. **Download And Verify kind** installs a pinned kind release safely. **Create A Multi-Node Cluster** writes a cluster configuration, starts the cluster and takes it apart again. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You need the node parts from Nodes, The Kubelet And The Container Runtime. Everything else in this module happens in a Linux shell, so the Foundation courses help: [Linux Fundamentals: The Shell](https://github.com/astrona-io/ATS148) for commands and paths, [Linux Fundamentals: Users And Permissions](https://github.com/astrona-io/ATS150) for `sudo` and the execute permission, [Linux Fundamentals: Text, Pipes And The Environment](https://github.com/astrona-io/ATS151) for `$(...)` and pipes, and [Linux Fundamentals: Packages, Disks And SSH](https://github.com/astrona-io/ATS153) for downloads and installed software. kind runs its nodes as Docker containers, which you listed and inspected in [Docker Fundamentals: Running Containers](https://github.com/astrona-io/ATS138), and you can use `docker` without `sudo` thanks to the `docker` group from [Docker Fundamentals: Container Basics](https://github.com/astrona-io/ATS136). The cluster configuration is a small YAML file, as in [YAML Fundamentals](https://github.com/astrona-io/ATS161).

## Your playground

This playground is different from the ones before: it is not a cluster but a fresh Ubuntu 24.04 virtual machine, so it needs QEMU on your computer. You are logged in as `student`, who may use `sudo`. Docker Engine and `kubectl` are installed, and the kind node image is already downloaded so that your cluster starts quickly. kind is not installed: that is your job.

Start your playground now and keep it running while you read. It takes a few minutes to boot:

<!-- astrona:playground -->
