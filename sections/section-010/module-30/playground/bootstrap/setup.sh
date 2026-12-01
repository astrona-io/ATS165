#!/usr/bin/env bash
# Runs inside the playground VM as the VM administrator user. astrona copies
# only this file into the VM, so the shared helpers are inlined below.
set -euo pipefail
# --- begin scripts/ci/lab-files/vm-helpers.sh ---
# Shared bootstrap helpers for the qemu lab and playground of ATS165, where
# the learner installs kind on a plain Ubuntu machine. Every qemu lab carries
# this file unchanged as bootstrap/helpers.sh (CI compares it with
# scripts/ci/lab-files/vm-helpers.sh). A playground has no helpers file in
# the VM, so its bootstrap/setup.sh carries an inlined copy.
#
# The VM boots from the ubuntu-qcow2-image base image, which is a kubeadm
# node: it has a kubelet and containerd but no Docker Engine. prepare_vm
# stops and removes those, install_docker installs the pinned Docker Engine
# from Docker's own apt repository (docs.docker.com/engine/install/ubuntu),
# install_kubectl installs the pinned kubectl binary, and preload_node pulls
# the kind node image once by its tag, so `kind create cluster` starts
# without a download. kind itself is not installed: installing it is the task.

# Pinned package versions from https://download.docker.com/linux/ubuntu
# (dists/noble/stable), checked 2026-12-01 for amd64 and arm64.
DOCKER_VERSION='5:29.10.1-1~ubuntu.24.04~noble'
CONTAINERD_VERSION='2.4.2-4~ubuntu.24.04~noble'
# Fingerprint of Docker's release signing key (download.docker.com/linux/ubuntu/gpg).
DOCKER_KEY_FINGERPRINT='9DC858229FC7DD38854AE2D88D81803C0EBFCD88'
# kubectl from dl.k8s.io, with the SHA-256 of each architecture's binary.
KUBECTL_VERSION='v1.35.0'
KUBECTL_SHA256_amd64='a2e984a18a0c063279d692533031c1eff93a262afcc0afdc517375432d060989'
KUBECTL_SHA256_arm64='58f82f9fe796c375c5c4b8439850b0f3f4d401a52434052f2df46035a8789e25'
# The node image of kind v0.31.0. Pulled by digest (the tag has since moved to
# a newer build), then tagged so `docker image ls` shows kindest/node:v1.35.0.
KIND_NODE_IMAGE='kindest/node:v1.35.0'
KIND_NODE_DIGEST='sha256:452d707d4862f52530247495d180205e029056831160e22870e37e3f6c1ac31f'

retry() {
  local attempt
  for attempt in 1 2 3 4 5; do
    "$@" && return 0
    echo "retry $attempt: $*" >&2
    sleep $((attempt * 5))
  done
  return 1
}

apt_get() {
  sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq "$@"
}

# Remove the kubeadm node packages of the base image (a second containerd
# would fight with Docker's), point Docker Engine at a registry mirror before
# it is installed, raise the inotify limits a multi-node kind cluster needs,
# and give the learner a sudo-capable account.
prepare_vm() {
  sudo systemctl disable --now kubelet containerd >/dev/null 2>&1 || true
  apt_get purge -y --allow-change-held-packages kubeadm kubelet kubectl cri-tools kubernetes-cni containerd runc >/dev/null 2>&1 || true
  sudo rm -f /etc/apt/sources.list.d/kubernetes.list /etc/apt/sources.list.d/kubernetes.sources /usr/local/bin/kubectl
  sudo rm -rf /etc/containerd /var/lib/containerd /etc/cni /opt/cni /etc/kubernetes /var/lib/kubelet
  sudo install -d -m 0755 /etc/docker
  printf '{\n  "registry-mirrors": ["https://mirror.gcr.io"]\n}\n' | sudo tee /etc/docker/daemon.json >/dev/null
  printf 'fs.inotify.max_user_watches = 524288\nfs.inotify.max_user_instances = 512\n' | sudo tee /etc/sysctl.d/90-kind.conf >/dev/null
  sudo sysctl -q --system
  getent passwd student >/dev/null || sudo useradd -m -s /bin/bash student
  printf 'student ALL=(ALL) NOPASSWD:ALL\n' | sudo tee /etc/sudoers.d/90-student >/dev/null
  sudo chmod 0440 /etc/sudoers.d/90-student
}

install_docker() {
  local fingerprint
  retry apt_get update
  retry apt_get install -y ca-certificates curl gnupg
  sudo install -m 0755 -d /etc/apt/keyrings
  retry sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  fingerprint=$(gpg --show-keys --with-colons /etc/apt/keyrings/docker.asc | awk -F: '/^fpr:/ {print $10; exit}')
  if [[ "$fingerprint" != "$DOCKER_KEY_FINGERPRINT" ]]; then
    echo "Docker's signing key has the fingerprint $fingerprint, not $DOCKER_KEY_FINGERPRINT" >&2
    return 1
  fi
  sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<SOURCES
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
SOURCES
  retry apt_get update
  retry apt_get install -y "docker-ce=$DOCKER_VERSION" "docker-ce-cli=$DOCKER_VERSION" \
    "containerd.io=$CONTAINERD_VERSION"
  sudo systemctl enable --now docker
  wait_for_docker
  # kind runs docker as the learner, without sudo.
  sudo usermod -aG docker student
}

wait_for_docker() {
  local attempt
  for attempt in $(seq 1 60); do
    sudo docker info >/dev/null 2>&1 && return 0
    sleep 2
  done
  echo 'Docker Engine did not start' >&2
  return 1
}

install_kubectl() {
  local arch sum work
  arch=$(dpkg --print-architecture)
  sum="KUBECTL_SHA256_$arch"
  work=$(mktemp -d)
  retry curl -fsSLo "$work/kubectl" "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/$arch/kubectl"
  echo "${!sum}  $work/kubectl" | sha256sum -c --quiet -
  sudo install -m 0755 "$work/kubectl" /usr/local/bin/kubectl
  rm -rf "$work"
}

preload_node() {
  local digests
  retry sudo docker pull -q "${KIND_NODE_IMAGE%%:*}@$KIND_NODE_DIGEST" >/dev/null
  sudo docker tag "${KIND_NODE_IMAGE%%:*}@$KIND_NODE_DIGEST" "$KIND_NODE_IMAGE"
  digests=$(sudo docker image inspect --format '{{join .RepoDigests " "}}' "$KIND_NODE_IMAGE")
  if [[ " $digests " != *"@$KIND_NODE_DIGEST "* ]]; then
    echo "$KIND_NODE_IMAGE has the digests $digests, not $KIND_NODE_DIGEST" >&2
    return 1
  fi
}

# Run a command as the learner, in the learner's home directory.
as_student() {
  # sudo --chdir needs a sudoers CWD rule, which the base image lacks; cd in a shell.
  sudo -u student -H sh -c 'cd /home/student && exec "$@"' sh "$@"
}
# --- end scripts/ci/lab-files/vm-helpers.sh ---
prepare_vm
install_docker
install_kubectl
preload_node
