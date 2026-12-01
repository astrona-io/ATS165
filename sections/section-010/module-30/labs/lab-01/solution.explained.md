---
title: Why Each Step Works
order: 1
summary: Why the checksum matters, how kind finds the preloaded image, and where the new context comes from.
---

# Why Each Step Works

This page explains what each step of the solution does on the machine. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why verify, and why compare twice

`sha256sum -c` proves that the file on disk is the file the `.sha256sum` file describes. Both come from the same release page, so this catches a broken or cut-off download. Comparing the value with the published one from the course (or another source you trust) also catches a release page that was changed. The `kind-installed` check computes the SHA-256 of `/usr/local/bin/kind` itself and compares it with the published value for the machine's processor.

## Why `install` and `/usr/local/bin`

`/usr/local/bin` is on every user's `PATH` and belongs to `root`, so `sudo` is needed. `install -m 0755` copies the file and makes it executable for everyone in one step; `cp` followed by `chmod +x` does the same in two.

## How kind uses the preloaded image

`--image` names the node image with its tag and digest. kind asks Docker whether the image is already there; it is, because the lab pulled `kindest/node:v1.35.0`, whose digest matches. So kind skips the download. The `cluster-created` check compares the image ID of each node container with that image.

## Where the context comes from

`kind create cluster` writes the cluster's address and credentials to `~/.kube/config` of the user who ran it, under the context `kind-first`, and makes it current. That is why the cluster must be created as `student`: the `nodes-ready` check runs `kubectl` as `student` with that context.
