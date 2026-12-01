# Summary

The control plane is the brain of a Kubernetes cluster. It has four components. The kube-apiserver is the front door: it authenticates, authorizes and admits every request, stores the result and tells watchers about the change. etcd is the key-value database that holds the whole cluster state, and only the API server talks to it. The kube-scheduler picks a node for each new pod by filtering and scoring the nodes, and writes its choice into the pod. The kube-controller-manager runs the controllers that keep the desired state.

In a kubeadm-style cluster such as kind, the control plane components run as static pods: the kubelet on the control plane node starts them from files in `/etc/kubernetes/manifests`, and their mirror pods in `kube-system` have the node as owner. The settings of each component are the flags on its command line, which you can read from the pod spec. When several copies run, leases in `kube-system` make sure that only one scheduler and one controller manager are active.

A request flows in one direction through the API server: `kubectl` sends the object, the API server stores it in etcd, the scheduler binds the pod to a node, the kubelet on that node starts it through the container runtime, and reports the status back. A pod that names a scheduler that does not run stays `Pending` with no events.

Key facts to remember:

- kube-apiserver (port 6443), etcd (port 2379), kube-scheduler, kube-controller-manager.
- Only the API server reads and writes etcd; no backup of etcd means no cluster after a loss.
- The scheduler only sets `spec.nodeName`; the kubelet starts the containers.
- Control plane pods are static pods; their labels are `component=<name>`.
- Leases hold one active scheduler and controller manager; the holder renews them.

<!-- astrona:playground:destroy -->
