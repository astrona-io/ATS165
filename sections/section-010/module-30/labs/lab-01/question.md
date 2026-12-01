# Install kind And Create A Two-Node Cluster

You are logged in to a fresh Ubuntu 24.04 machine as `student`, who may use `sudo`. Docker Engine and `kubectl` are installed; kind is not. The image `kindest/node:v1.35.0` is already pulled.

1. Install kind v0.31.0 from the kind release on GitHub as `/usr/local/bin/kind`. Verify the download against the release's published SHA-256 checksum before you install it.
2. As `student`, create a kind cluster named `first` with one control plane node and one worker node, both from `kindest/node:v1.35.0`.
3. In that cluster, create the namespace `first-165-010-03-01`.

You are done when `astrona submit --watch` shows every check passing. Do not install kind with a package manager or `go install`, and keep the cluster running.
