# Schedule A Waiting Pod And Report The Control Plane

The pod `waiting` in the namespace `bridge-165-010-01-01` stays `Pending`. The manifest `~/resources/waiting.yaml` describes it.

1. Make the pod `waiting` run, handled by the default scheduler. Keep its name, namespace and container image.
2. Create the ConfigMap `control-plane-report` in `bridge-165-010-01-01` with two keys, read from the live control plane pods:
   - `etcd-image`: the full container image of etcd;
   - `service-cidr`: the value of the API server flag `--service-cluster-ip-range`.

You are done when `astrona submit --watch` shows every check passing. Do not change anything in the namespace `kube-system`.
