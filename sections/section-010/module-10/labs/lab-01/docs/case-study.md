# Starting Environment

The namespace `bridge-165-010-01-01` holds the pod `waiting` (label `app: waiting`, container `nginx`). The pod sets `schedulerName: astro-scheduler`, and no scheduler of that name runs in the cluster, so the pod stays `Pending`. The control plane runs as static pods in `kube-system` with the labels `component=etcd`, `component=kube-apiserver`, `component=kube-scheduler` and `component=kube-controller-manager`.

The lab terminal has the manifest `~/resources/waiting.yaml`, the same pod as in the cluster.
