# Install kind And Create A Two-Node Cluster — Solution

You solve this lab in the VM's terminal, as `student`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: download and verify kind (check `kind-installed`)

```sh
arch=$(dpkg --print-architecture)
curl -fsSLO https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0/kind-linux-$arch
curl -fsSLO https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0/kind-linux-$arch.sha256sum
sha256sum -c kind-linux-$arch.sha256sum
```

The last command prints `kind-linux-amd64: OK` (or `arm64`). Compare the value in the `.sha256sum` file with the published one: `eb244cbafcc157dff60cf68693c14c9a75c4e6e6fedaf9cd71c58117cb93e3fa` for `amd64`, `8e1014e87c34901cc422a1445866835d1e666f2a61301c27e722bdeab5a1f7e4` for `arm64`. Then install it:

```sh
sudo install -m 0755 kind-linux-$arch /usr/local/bin/kind
kind version
```

## Step 2: create the cluster (check `cluster-created`)

Open `kind-first.yaml` in `nano` and add this:

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
- role: worker
```

Create the cluster with the pinned node image:

```sh
kind create cluster --name first \
  --image kindest/node:v1.35.0@sha256:452d707d4862f52530247495d180205e029056831160e22870e37e3f6c1ac31f \
  --config kind-first.yaml
kind get nodes --name first
```

The nodes are `first-worker` and `first-control-plane`.

## Step 3: create the namespace (check `nodes-ready`)

kind made `kind-first` the current context:

```sh
kubectl wait --for=condition=Ready node --all --timeout=120s
kubectl get nodes
kubectl create namespace first-165-010-03-01
```

Both nodes show `Ready` and `v1.35.0`.

## Check your work

```sh
astrona submit
```

Every check passes.
