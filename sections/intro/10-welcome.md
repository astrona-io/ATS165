# Welcome To The Course

Welcome, and thank you for joining. This course is about one question: what is a Kubernetes cluster made of, and which part does what? You will look inside real clusters on your own machine, follow a pod from your command to a running container, and at the end build a cluster yourself with kind.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who are new to Kubernetes. You should know what a container is and be able to run a few commands in a terminal, such as `cd`, `ls` and `cat`. It helps to have read [Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164) first, because this course builds on the desired state and the reconcile loop. You do not need any cloud platform. The course explains every term the first time it appears.

The course is part of the Kubernetes Fundamentals track of Astrona.io, and it is worth 15% of the track. The track has no exam of its own. It follows the curriculum of the Kubernetes and Cloud Native Associate (KCNA) exam from the Cloud Native Computing Foundation (CNCF) and the Linux Foundation, so it is also a good start if you plan to take that exam later. Each module names the part of the KCNA curriculum it covers.

## What you will be able to do

When you finish, you will be able to:

- Name the parts of the control plane and say what the API server, etcd, the scheduler and the controller manager each do.
- Follow a request from `kubectl` through the API server to a pod that runs on a node.
- Describe what the kubelet, the container runtime and kube-proxy do on every node.
- Read the state of a node, label it, and stop new pods from landing on it.
- Install kind on a Linux machine, check the download, and create a cluster with more than one node.

## Words you will see

A few words come back on almost every page. The course uses the real Kubernetes terms, because these are the words you meet in the documentation, in the logs and in `kubectl` output.

- **Container:** a process that runs from an image, with its own files and its own view of the system.
- **Cluster:** a group of machines that run Kubernetes together.
- **Node:** one machine in the cluster. The control plane node runs the cluster's management parts; a worker node runs your applications.
- **Pod:** the smallest unit Kubernetes runs. A pod holds one or more containers that share a network address.
- **Deployment:** an object that keeps a number of identical pods running and replaces them when they fail.
- **Namespace:** a named group of objects inside a cluster.
- **Manifest:** a YAML file that describes a Kubernetes object you want to create.
- **kubectl:** the Kubernetes command-line tool. It sends your requests to the cluster.

Each module defines the other terms it needs when they first appear.

## The example application

Every example and lab uses the same small set of names, so you can focus on Kubernetes and not on a new application each time. The workloads have short names: `bridge`, `scout`, `probe` and `waiting`. Most of them run in a namespace called `starfleet`.

The names have no technical meaning. They are just easy to tell apart in a command or a log line. In a lab, the namespace names get a number at the end, for example `bridge-165-010-01-01`, so that each lab has its own namespace and labs never get in each other's way.

## How the course is laid out

The course is one section with several modules, and each module covers one topic. A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module and repeats the key ideas.

Every module comes with a playground. A playground is a private, ungraded practice environment that runs on your machine. In most modules it is a kind cluster: kind (Kubernetes in Docker) is a tool that runs each Kubernetes node as a container, and a cluster starts in about a minute. In the last module, where you install kind yourself, the playground and the lab are an Ubuntu virtual machine instead. You use the playground to follow the hands-on steps in the parts. Labs run in their own separate cluster, so you can try things in the playground without any risk to your lab score.

## How to read a page

Each part reads like a short chapter of a book. It opens with the problem it solves, explains how Kubernetes works, and then shows it on the playground. You run each command yourself and compare your output with the output on the page. Names that Kubernetes makes up, such as the random end of a pod name, and ages such as `15s` are different on your screen.

Each part ends with a "Common pitfalls" box. It lists the mistakes people make most often with that topic. Read it carefully, because many problems in real clusters come from exactly these details.

When you reach a lab, try to solve the task on your own first. The task tells you what the result must look like, and the platform checks your cluster when you submit. Open the solution only when you are done or truly stuck.

Ready? The next page shows you how to set up your machine for the course.
