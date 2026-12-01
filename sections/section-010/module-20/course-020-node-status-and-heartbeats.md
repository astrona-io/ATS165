# Node Status And Heartbeats

A node can be busy, full, short of memory or simply gone. The scheduler must know before it places a pod there, and the controllers must know when the pods of a node need a new home. This part shows how a node reports its state, and how the control plane notices when the reports stop.

## Describe a node

`kubectl describe node` prints everything the cluster knows about a node. The output is long; this is its first part:

```sh
kubectl describe node astro-ats-165-playground-010-02-worker
```

```text
Name:               astro-ats-165-playground-010-02-worker
Roles:              <none>
Labels:             beta.kubernetes.io/arch=arm64
                    beta.kubernetes.io/os=linux
                    kubernetes.io/arch=arm64
                    kubernetes.io/hostname=astro-ats-165-playground-010-02-worker
                    kubernetes.io/os=linux
Annotations:        node.alpha.kubernetes.io/ttl: 0
                    volumes.kubernetes.io/controller-managed-attach-detach: true
CreationTimestamp:  Tue, 01 Dec 2026 13:08:35 +0100
Taints:             <none>
Unschedulable:      false
Lease:
  HolderIdentity:  astro-ats-165-playground-010-02-worker
  AcquireTime:     <unset>
  RenewTime:       Tue, 01 Dec 2026 13:15:43 +0100
Conditions:
  Type             Status  LastHeartbeatTime                 LastTransitionTime                Reason                       Message
  ----             ------  -----------------                 ------------------                ------                       -------
  MemoryPressure   False   Tue, 01 Dec 2026 13:13:31 +0100   Tue, 01 Dec 2026 13:08:35 +0100   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     False   Tue, 01 Dec 2026 13:13:31 +0100   Tue, 01 Dec 2026 13:08:35 +0100   KubeletHasNoDiskPressure     kubelet has no disk pressure
  PIDPressure      False   Tue, 01 Dec 2026 13:13:31 +0100   Tue, 01 Dec 2026 13:08:35 +0100   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    Tue, 01 Dec 2026 13:13:31 +0100   Tue, 01 Dec 2026 13:08:51 +0100   KubeletReady                 kubelet is posting ready status
Addresses:
  InternalIP:  10.89.0.28
  Hostname:    astro-ats-165-playground-010-02-worker
Capacity:
  cpu:                6
  ephemeral-storage:  104266732Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  hugepages-32Mi:     0
  hugepages-64Ki:     0
  memory:             22841636Ki
  pods:               110
Allocatable:
  cpu:                6
  ephemeral-storage:  104266732Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  hugepages-32Mi:     0
  hugepages-64Ki:     0
  memory:             22841636Ki
  pods:               110
```

The output is shortened here; it goes on with the system information, the pods on the node and the events. Your numbers for CPU, memory and storage come from your own machine and differ.

## Conditions

The `Conditions` table is the health report of the kubelet. Each condition is `True` or `False`:

- `Ready`: the node is healthy and can run pods. This is the condition behind `STATUS` in `kubectl get nodes`.
- `MemoryPressure`, `DiskPressure`, `PIDPressure`: the node is short of memory, disk space or process IDs. When one of them is `True`, the kubelet starts to evict pods, and the scheduler stops placing new ones there.

All three pressure conditions should be `False` and `Ready` should be `True`, as they are here.

## Capacity and allocatable

`Capacity` is the total size of the node: CPU cores, memory and the maximum number of pods (110 by default). `Allocatable` is the part that pods may use: capacity minus what the administrator reserves for the operating system and the kubelet. The scheduler compares the resource requests of a pod with the allocatable resources that are still free. In a kind node nothing is reserved, so both are the same.

Further down, the output shows `PodCIDR: 10.244.1.0/24`. That is the address block of this node: every pod on the worker gets an IP address from it, which is why the pods you started had addresses such as `10.244.1.2`.

## Heartbeats and node leases

The kubelet proves that it is alive in two ways. It updates the node's status when something changes, and it renews a small Lease object very often, every ten seconds by default. Lease updates are cheap, so they work as the heartbeat even in very large clusters. The leases live in the namespace `kube-node-lease`, one per node:

```sh
kubectl -n kube-node-lease get leases
```

```text
NAME                                            HOLDER                                          AGE
astro-ats-165-playground-010-02-control-plane   astro-ats-165-playground-010-02-control-plane   2m38s
astro-ats-165-playground-010-02-worker          astro-ats-165-playground-010-02-worker          2m17s
```

Each lease is named after its node and held by the kubelet of that node. The `Lease:` block in the `describe` output above shows its last `RenewTime`.

## When a node goes quiet

The node lifecycle controller in the kube-controller-manager watches these heartbeats. When a node stops renewing its lease for longer than a grace period, the controller sets the node's `Ready` condition to `Unknown`, and `kubectl get nodes` shows `NotReady`. It also adds a taint to the node, so the scheduler places no new pods there.

The pods on that node are not removed at once: the network may come back. By default, Kubernetes waits five minutes; then it evicts the pods, and their controllers, such as a ReplicaSet, create replacements on other nodes. A bare pod without a controller is just gone. This is one more reason to run applications from Deployments.

The next part shows how you steer pods to a node yourself, and how you take a node out of service on purpose.

## Common pitfalls

> [!WARNING]
> - `Capacity` is not what is free. The scheduler uses `Allocatable` minus the requests of the pods already on the node.
> - A `NotReady` node does not mean its containers stopped. The node may only have lost its connection to the API server.
> - Pods of a lost node are replaced only when a controller owns them, and only after the eviction delay.
