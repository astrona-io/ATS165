# The API Server And etcd

Every request you make with `kubectl` goes somewhere. Every controller reads the desired state from somewhere. In Kubernetes, that somewhere is always the same place: the API server. This part shows the API server, the database behind it, and how to look at both on your playground.

## The control plane at a glance

A Kubernetes cluster has two kinds of nodes. The control plane node runs the components that manage the cluster. Worker nodes run your applications. In a small cluster such as your playground, there is one control plane node; in production, there are often three, so that the cluster keeps working when one fails.

The control plane has four components:

- **kube-apiserver:** the front door. It receives every request, checks it and stores the result.
- **etcd:** a key-value database that holds the whole state of the cluster.
- **kube-scheduler:** picks a node for each new pod.
- **kube-controller-manager:** runs the controllers that keep the desired state.

![Diagram: kubectl talks to kube-apiserver on port 6443; only the API server talks to etcd on port 2379; the scheduler and the controller manager watch the API server and write back to it](images/control-plane.svg)

The drawing shows the rule that shapes everything else: only the API server reads and writes etcd. The scheduler, the controller manager, the kubelets and you all go through the API server.

## Find the components on your playground

In your playground, the control plane components run as pods in the namespace `kube-system`. List them with the node each one runs on:

```sh
kubectl -n kube-system get pods -o wide
```

```text
NAME                                                                    READY   STATUS    RESTARTS   AGE   IP           NODE                                            NOMINATED NODE   READINESS GATES
coredns-7d764666f9-4xfzs                                                1/1     Running   0          23s   10.244.0.2   astro-ats-165-playground-010-01-control-plane   <none>           <none>
coredns-7d764666f9-pgq2d                                                1/1     Running   0          23s   10.244.0.3   astro-ats-165-playground-010-01-control-plane   <none>           <none>
etcd-astro-ats-165-playground-010-01-control-plane                      1/1     Running   0          33s   10.89.0.27   astro-ats-165-playground-010-01-control-plane   <none>           <none>
kindnet-nth7b                                                           1/1     Running   0          18s   10.89.0.28   astro-ats-165-playground-010-01-worker          <none>           <none>
kindnet-s5g9w                                                           1/1     Running   0          23s   10.89.0.27   astro-ats-165-playground-010-01-control-plane   <none>           <none>
kube-apiserver-astro-ats-165-playground-010-01-control-plane            1/1     Running   0          33s   10.89.0.27   astro-ats-165-playground-010-01-control-plane   <none>           <none>
kube-controller-manager-astro-ats-165-playground-010-01-control-plane   1/1     Running   0          33s   10.89.0.27   astro-ats-165-playground-010-01-control-plane   <none>           <none>
kube-proxy-gx8hc                                                        1/1     Running   0          23s   10.89.0.27   astro-ats-165-playground-010-01-control-plane   <none>           <none>
kube-proxy-xfsv2                                                        1/1     Running   0          18s   10.89.0.28   astro-ats-165-playground-010-01-worker          <none>           <none>
kube-scheduler-astro-ats-165-playground-010-01-control-plane            1/1     Running   0          33s   10.89.0.27   astro-ats-165-playground-010-01-control-plane   <none>           <none>
```

The four control plane pods have the node name at the end of their own name: `etcd-…`, `kube-apiserver-…`, `kube-controller-manager-…` and `kube-scheduler-…`. All four run on the control plane node and use the node's own IP address, `10.89.0.27` here. The other pods, CoreDNS, kindnet and kube-proxy, are cluster add-ons and node parts; the next module explains kube-proxy.

Ask the cluster where its front door is:

```sh
kubectl cluster-info
```

```text
Kubernetes control plane is running at https://127.0.0.1:54333
CoreDNS is running at https://127.0.0.1:54333/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy

To further debug and diagnose cluster problems, use 'kubectl cluster-info dump'.
```

"Kubernetes control plane" here means the API server. kind forwards a random port on your computer, `54333` in this example, to port 6443 of the API server inside the control plane node. The port on your screen is different.

## The API server

The API server is an HTTPS server. Every `kubectl` command becomes an HTTP request to it: `kubectl get pods` is a `GET`, `kubectl apply` a `POST` or a `PATCH`, `kubectl delete` a `DELETE`. For each request, the API server does three things in order:

1. **Authentication:** who sends the request? Your kubeconfig carries a client certificate that names you.
2. **Authorization:** may this user do this? The playground allows everything to the admin user.
3. **Admission:** is the object acceptable? Admission can reject an object or add default values to it.

Only then does the API server write the object to etcd and answer. It also tells everyone who watches that kind of object that something changed. That watch is how controllers and the scheduler learn about new work without asking again and again.

The API server reports its own health on special paths. Ask it whether it is ready:

```sh
kubectl get --raw='/readyz'; echo
```

```text
ok
```

Add `?verbose` to see each check. The list is long, so look at the end only:

```sh
kubectl get --raw='/livez?verbose' | tail -2
```

```text
[+]poststarthook/apiservice-openapiv3-controller ok
livez check passed
```

`/livez` answers "is the process alive", and `/readyz` answers "can it serve requests now". The full list includes a line `[+]etcd ok`: the API server is ready only when it can reach etcd.

## Read the settings of the API server

The settings of a control plane component are the flags on its command line. The pod spec shows them. Print the command of the API server one flag per line, and keep four interesting ones:

```sh
kubectl -n kube-system get pods -l component=kube-apiserver \
  -o jsonpath='{range .items[0].spec.containers[0].command[*]}{@}{"\n"}{end}' \
  | grep -E 'etcd-servers|service-cluster|secure-port|authorization-mode'
```

```text
--authorization-mode=Node,RBAC
--etcd-servers=https://127.0.0.1:2379
--secure-port=6443
--service-cluster-ip-range=10.96.0.0/16
```

- `--secure-port=6443`: the HTTPS port of the API server.
- `--etcd-servers`: where etcd listens. The API server and etcd run on the same node, so the address is `127.0.0.1`, port 2379.
- `--authorization-mode=Node,RBAC`: how the API server decides what a user may do. RBAC, role-based access control, is a topic of its own later in the track.
- `--service-cluster-ip-range`: the block of addresses from which Services get their virtual IP address.

The label `component=kube-apiserver` selects the pod without typing its long name. The other control plane pods have the labels `component=etcd`, `component=kube-scheduler` and `component=kube-controller-manager`.

## etcd

etcd stores every object of the cluster: every pod, Deployment, Secret and node, with its spec and status. It is a distributed key-value database. In production, three or five etcd members run together and agree on every write, so the data survives the loss of a member. Your playground has one.

Find the etcd image and its version:

```sh
kubectl -n kube-system get pods -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}{"\n"}'
```

```text
registry.k8s.io/etcd:3.6.6-0
```

You never talk to etcd yourself in normal work. If you lose etcd and have no backup, you lose the cluster: every object is gone, even when the containers still run on the nodes. Backing up etcd is one of the most important jobs of a cluster administrator.

You have seen the front door and the database. The next part shows the two components that make decisions: the scheduler and the controller manager.

## Common pitfalls

> [!WARNING]
> - Do not point any program but the API server at etcd. Everything else, controllers included, goes through the API server.
> - `kubectl get componentstatuses` is deprecated and prints a warning. Use `kubectl get --raw='/readyz?verbose'` to check the control plane.
> - The port from `kubectl cluster-info` belongs to your machine, not to the cluster. Inside the cluster, the API server listens on 6443.
