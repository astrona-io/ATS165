# Playground Guide: Install kind And Create A Cluster

This playground is a fresh Ubuntu 24.04 virtual machine. You are logged in as `student`, who may use `sudo`. Docker Engine and `kubectl` are installed, and the node image `kindest/node:v1.35.0` is already downloaded. kind is not installed.

## Install kind

```sh
arch=$(dpkg --print-architecture)
curl -fsSLO https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0/kind-linux-$arch
curl -fsSLO https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0/kind-linux-$arch.sha256sum
sha256sum -c kind-linux-$arch.sha256sum
sudo install -m 0755 kind-linux-$arch /usr/local/bin/kind
kind version
```

## Create a cluster

Write `kind-first.yaml` with one `control-plane` and one `worker` node, then:

```sh
kind create cluster --name first --image kindest/node:v1.35.0@sha256:452d707d4862f52530247495d180205e029056831160e22870e37e3f6c1ac31f --config kind-first.yaml
kind get nodes --name first
kubectl get nodes
```

## Clean up

```sh
kind delete cluster --name first
```

The summary page of the module removes the playground.
