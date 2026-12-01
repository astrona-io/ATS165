# Summary

Every node runs three Kubernetes parts. The kubelet is a systemd service that registers the node, watches the API server for pods bound to its node, runs them and reports their status. It starts containers through the Container Runtime Interface (CRI), so any CRI runtime works; kind nodes use containerd. kube-proxy runs as a DaemonSet pod on every node and writes the network rules that make Services work. A network plugin, kindnet in kind, gives every pod an address from the node's pod CIDR.

`kubectl describe node` shows a node's health and size. The `Ready` condition must be `True`; the pressure conditions must be `False`. `Capacity` is the total size, and `Allocatable` is what pods may use. The kubelet renews a Lease in `kube-node-lease` as a heartbeat. When the heartbeats stop, the node lifecycle controller marks the node `NotReady` and taints it, and after a delay the pods are evicted and their controllers replace them elsewhere.

A pod's `nodeSelector` sends it only to nodes with matching labels; without such a node it stays `Pending` with a `FailedScheduling` event. `kubectl label node` adds a label. `kubectl cordon` marks a node `SchedulingDisabled`: running pods stay, new pods go elsewhere or wait. `kubectl uncordon` reverses it, and `kubectl drain` cordons and evicts the pods.

Key facts to remember:

- kubelet (systemd service), container runtime (CRI: containerd or CRI-O), kube-proxy (DaemonSet).
- `Ready` condition, pressure conditions, `Capacity` and `Allocatable`.
- Node heartbeats are Leases in `kube-node-lease`.
- `nodeSelector` plus `kubectl label node` steer a pod to a node.
- Cordon stops new pods; drain also evicts running ones; uncordon undoes both marks.

<!-- astrona:playground:destroy -->
