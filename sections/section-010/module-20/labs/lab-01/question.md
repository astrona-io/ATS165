# Place A Pod And Take The Worker Out Of Service

The pod `scout` in the namespace `starfleet-165-010-02-01` stays `Pending`. The worker node is `astro-ats-165-lab-010-02-01-worker`.

1. Make `scout` run on the worker node. Do not change or recreate the pod.
2. Mark the worker node so that no new pods are scheduled on it, while `scout` keeps running.
3. Create the ConfigMap `node-report` in `starfleet-165-010-02-01` with two keys, read from the worker node:
   - `runtime`: the container runtime version it reports, for example `containerd://1.2.3`;
   - `kubelet`: its kubelet version.

You are done when `astrona submit --watch` shows every check passing. Do not change the control plane node.
