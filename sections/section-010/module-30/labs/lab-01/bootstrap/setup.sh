#!/usr/bin/env bash
# Starting state of ats-165-lab-010-03-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
lab="ats-165-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
prepare_vm
install_docker
install_kubectl
preload_node
# The VM starts without kind: installing it is the task.
sudo rm -f /usr/local/bin/kind
if command -v kind >/dev/null; then
  echo 'The base image already has kind; this lab needs a VM without it' >&2
  exit 1
fi
