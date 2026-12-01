#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the VM administrator user; every command the learner types runs as student.
set -euo pipefail
lab="ats-165-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
arch=$(dpkg --print-architecture)
release=https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0
retry as_student curl -fsSLO "$release/kind-linux-$arch"
retry as_student curl -fsSLO "$release/kind-linux-$arch.sha256sum"
as_student sha256sum -c "kind-linux-$arch.sha256sum"
sudo install -m 0755 "/home/student/kind-linux-$arch" /usr/local/bin/kind
as_student rm "kind-linux-$arch" "kind-linux-$arch.sha256sum"
sudo install -o student -g student -m 0644 "$lab_directory/solution/kind-first.yaml" /home/student/kind-first.yaml
as_student kind create cluster --name first \
  --image kindest/node:v1.35.0@sha256:452d707d4862f52530247495d180205e029056831160e22870e37e3f6c1ac31f \
  --config kind-first.yaml --wait 180s
as_student kubectl --context kind-first create namespace first-165-010-03-01
