# Summary

kind runs Kubernetes in Docker: each node is a container started from a `kindest/node` image, with systemd, a kubelet and containerd inside, and kind uses kubeadm in those containers to build the cluster. It starts a cluster in about a minute, which makes it the tool for learning, testing and CI, but not for production.

To install kind, you download the release binary for your processor (`dpkg --print-architecture`), verify it with `sha256sum -c` against the published `.sha256sum` file, compare the value with a source you trust, and copy it to `/usr/local/bin` with `sudo install -m 0755`. A file that fails the check is deleted, never installed.

A configuration file with `kind: Cluster` and a `nodes` list sets the shape of the cluster. `kind create cluster --name <name> --image <node image> --config <file>` creates it, writes the context `kind-<name>` to your kubeconfig and makes it current. `kind get clusters` and `kind get nodes` list clusters and node containers, and `kind delete cluster --name <name>` removes them.

Key facts to remember:

- One container per node, all from the same `kindest/node` image; its tag sets the Kubernetes version.
- Verify every downloaded binary with its SHA-256 checksum before you run it.
- `/usr/local/bin` holds programs installed by hand for every user.
- The context of a kind cluster is `kind-<cluster name>`.
- Always pass the cluster name: the default is `kind`.

<!-- astrona:playground:destroy -->
