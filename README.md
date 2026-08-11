
# Inception of Things

This repository is a 42 School Inception of Things project using Kubernetes, Vagrant, and GitOps tooling.

## Requirements

Install the following before starting:

- Vagrant
- VirtualBox
- A working internet connection for downloading boxes and packages

## Project structure

- p1: cluster bootstrapping and worker/control-plane setup
- p2: sample apps exposed through ingress domains
- p3: ArgoCD installation and GitOps deployment
- bonus: extra Git/Gitea and ArgoCD setup

## Local domains

Add these lines to your hosts file `/etc/hosts`:

```bash
192.168.56.110 app1.com
192.168.56.110 app2.com
192.168.56.110 app3.com
192.168.56.115 argocd.local
192.168.56.115 wil.local
```
❗️❗️  if not set the domains the cannot access the apps

## How to run each project

### Project 1: (p1)

```bash
cd p1
vagrant up
# After that, the cluster nodes will be created with the scripts inside the project.
vagrant ssh
kubectl get nodes -o wide
```

output:

```bash
NAME      STATUS   ROLES                  VERSION   KUBERNETES VERSION
masterS   Ready    control-plane,master   v1.25.2   v1.25.2
workerSW  Ready    <none>                 v1.25.2   v1.25.2
```

### Project 2: (p2)

```bash
cd p2
vagrant up
```
This project deploys the sample applications and their services/ingresses.

- You can access the apps1 at http://app1.com
- You can access the apps2 at http://app2.com
- You can access the apps3 at http://app3.com

### Project 3: (p3)

```bash
cd p3
vagrant up
```
This creates the ArgoCD environment and installs the GitOps project.

- You can access the ArgoCD UI at http://argocd.local
- You can access the GitOps project at http://wil.local

### bonus

```bash
cd bonus
vagrant up
```

This project adds the optional Gitea/ArgoCD workflow used for Git-based delivery.

- You can access the Gitea UI at http://192.168.56.115
- You can access the ArgoCD UI at http://argocd.local
- You can access the GitOps project at http://wil.local

## Architecture and box notes

The Vagrantfiles in p3 and bonus define `ARCH = "arm64"` and `OS = "linux"`.

If you are using an amd64 workstation, change the architecture value from `arm64` to `amd64` inside both Vagrantfiles before running `vagrant up`.

```ruby
ARCH = "amd64"
```

Also make sure the VM box image matches the CPU architecture you are using. For amd64, use a compatible amd64 box such as `bento/ubuntu-24.04` or another x86-compatible Ubuntu box. If your host is Apple Silicon or another arm64 machine, keep `ARCH = "arm64"` and use an arm64-compatible box.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Notes
This repository is intended for local development and testing in a Vagrant-based Kubernetes environment.
