# The Scheduler And The Controller Manager

The API server stores what you want, but it does not act on it. Two other control plane components do: the scheduler decides where a new pod runs, and the controller manager makes sure the objects you asked for exist. This part shows both, and the trick that stops two copies of them from making the same decision twice.

## The scheduler

A new pod starts without a node. Its `spec.nodeName` is empty, and its status is `Pending`. The kube-scheduler watches for such pods. For each one, it works in two steps:

1. **Filtering:** remove every node that cannot run the pod. A node is out when it does not have enough free CPU or memory for the pod's requests, when it does not have a label the pod asks for, or when it has a taint the pod does not tolerate.
2. **Scoring:** rank the nodes that are left, for example by how evenly the pods would be spread, and pick the best one.

The scheduler then writes the node's name into the pod. This write is called binding. The scheduler never starts a container itself; it only records its decision in the API server.

Your playground has a taint on the control plane node, which keeps normal pods off it:

```sh
kubectl get node astro-ats-165-playground-010-01-control-plane -o jsonpath='{.spec.taints}{"\n"}'
```

```text
[{"effect":"NoSchedule","key":"node-role.kubernetes.io/control-plane"}]
```

So the scheduler filters out the control plane node for your pods, and every pod you create lands on the worker.

## Which scheduler handles a pod

Every pod names the scheduler that should place it in `spec.schedulerName`. When you do not set it, the API server fills in `default-scheduler`, which is the kube-scheduler. A cluster can run more than one scheduler, and a pod that names a scheduler that does not exist simply waits. You see this at work in the next part.

## The controller manager

The kube-controller-manager is one program that runs many controllers: the Deployment controller, the ReplicaSet controller, the Node controller that notices when a node stops reporting, the Job controller, and many more. Each runs its own reconcile loop, which you met in [Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164). Running them in one process keeps the control plane small.

Like the scheduler, a controller never starts containers. It creates, changes or deletes objects through the API server. The ReplicaSet controller, for example, creates pod objects; the scheduler places them; the kubelet starts them.

## Static pods: how the control plane starts itself

There is a chicken-and-egg problem here. The control plane components run as pods, but pods need a running API server, a scheduler and controllers. How do they start?

The answer is static pods. The kubelet on the control plane node reads pod manifests straight from a directory on disk, `/etc/kubernetes/manifests`, and starts them without asking the API server. In your playground, that directory holds four files: `etcd.yaml`, `kube-apiserver.yaml`, `kube-controller-manager.yaml` and `kube-scheduler.yaml`. The kubelet then reports a read-only copy of each pod, a mirror pod, to the API server, so that you can see it with `kubectl`. The owner of a mirror pod is the node:

```sh
kubectl -n kube-system get pods -l tier=control-plane \
  -o 'custom-columns=NAME:.metadata.name,NODE:.spec.nodeName,OWNER:.metadata.ownerReferences[0].kind'
```

```text
NAME                                                                    NODE                                            OWNER
etcd-astro-ats-165-playground-010-01-control-plane                      astro-ats-165-playground-010-01-control-plane   Node
kube-apiserver-astro-ats-165-playground-010-01-control-plane            astro-ats-165-playground-010-01-control-plane   Node
kube-controller-manager-astro-ats-165-playground-010-01-control-plane   astro-ats-165-playground-010-01-control-plane   Node
kube-scheduler-astro-ats-165-playground-010-01-control-plane            astro-ats-165-playground-010-01-control-plane   Node
```

If you delete a mirror pod with `kubectl`, the kubelet creates it again at once, because the file on disk is still there. To change a static pod, an administrator edits its file on the node.

## Leases: one active copy at a time

A production cluster runs three control plane nodes, so it runs three schedulers and three controller managers. If all three schedulers placed the same pod, they would fight. To prevent this, each of them tries to hold a lease, a small object in the API server that says who is in charge right now. Only the holder works; the others wait and take over when the holder stops renewing the lease. This is called leader election.

List the leases in `kube-system`:

```sh
kubectl -n kube-system get leases
```

```text
NAME                                   HOLDER                                                                               AGE
apiserver-yle7lr2o3nnkiuz4mm3sdg4gc4   apiserver-yle7lr2o3nnkiuz4mm3sdg4gc4_5cab4d41-67c2-49b3-8fe9-07e6a2118d79            34s
kube-controller-manager                astro-ats-165-playground-010-01-control-plane_c639f567-b815-478e-80e9-049208504754   31s
kube-scheduler                         astro-ats-165-playground-010-01-control-plane_a91be87e-7fbd-45f1-bb8b-597d0514821a   29s
```

The `kube-scheduler` and `kube-controller-manager` leases name their holder: the control plane node plus a random ID for this run of the program. The `apiserver-…` lease is different: every API server keeps one to say that it is alive, because all API servers serve requests at the same time. Look at how long a lease lasts:

```sh
kubectl -n kube-system get lease kube-scheduler -o jsonpath='{.spec.leaseDurationSeconds}{"\n"}'
```

```text
15
```

If the holder does not renew the lease within 15 seconds, another scheduler may take it over.

You now know who decides where pods run and who keeps objects in their desired state. The next part puts all the components together and follows one pod from start to end.

## Common pitfalls

> [!WARNING]
> - The scheduler only writes a node name. If a pod has a node but does not start, look at the kubelet and the image, not the scheduler.
> - Deleting a control plane pod with `kubectl` does not stop the component. The kubelet starts it again from its static pod file.
> - More than one scheduler or controller manager pod is normal on a cluster with several control plane nodes. The lease shows which one works.
