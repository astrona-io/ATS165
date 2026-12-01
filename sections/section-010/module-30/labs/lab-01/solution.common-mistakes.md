---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## `kind-installed` stays red

- The binary is for the wrong processor. Check `dpkg --print-architecture` and download the matching file.
- `curl` ran without `-L` and saved a redirect page. `sha256sum -c` says `FAILED`; delete the file and download again with `-L`.
- kind was installed with `go install` or from another release. Install the v0.31.0 release binary.

## `cluster-created` stays red

- The cluster was created with `sudo kind ...`. It works, but the context belongs to `root`. Delete it with `sudo kind delete cluster --name first` and create it again as `student`.
- The cluster has another name, or only one node. Delete it with `kind delete cluster --name <name>` and create it with `--name first` and the configuration file.
- The node image is another version. Pass `--image` with `kindest/node:v1.35.0`.

## `nodes-ready` stays red

- The nodes are still starting. Wait with `kubectl wait --for=condition=Ready node --all --timeout=120s`.
- The namespace was created in another cluster. Check `kubectl config current-context`; it must be `kind-first`.
