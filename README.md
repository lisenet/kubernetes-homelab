# kubernetes-homelab

A repository to keep resources and configuration files used with my Kubernetes homelab.

[![version](https://img.shields.io/badge/Kubernetes-1.37-blue)](https://github.com/lisenet/kubernetes-homelab/blob/master/README.md)
[![operating system](https://img.shields.io/badge/Rocky-9-blue)](https://github.com/lisenet/kubernetes-homelab/blob/master/README.md)
[![ansible](https://img.shields.io/badge/Ansible-15.1.0-blue)](https://github.com/lisenet/kubernetes-homelab/blob/master/ansible/README.md)
[![python](https://img.shields.io/badge/Python-3.14-blue)](https://github.com/lisenet/kubernetes-homelab/blob/master/ansible/README.md)
[![license](https://img.shields.io/github/license/lisenet/kubernetes-homelab)](https://github.com/lisenet/kubernetes-homelab/blob/master/LICENSE)
[![last commit](https://img.shields.io/github/last-commit/lisenet/kubernetes-homelab)](https://github.com/lisenet/kubernetes-homelab/commits/master)
[![commit activity](https://img.shields.io/github/commit-activity/y/lisenet/kubernetes-homelab)](https://github.com/lisenet/kubernetes-homelab/commits/master)
[![issues](https://img.shields.io/github/issues/lisenet/kubernetes-homelab)](https://github.com/lisenet/kubernetes-homelab/issues)
[![pull_requests_closed](https://img.shields.io/github/issues-pr-closed/lisenet/kubernetes-homelab)](https://github.com/lisenet/kubernetes-homelab/pulls)

# Quick Links

1. [Content of the Repository](#content-of-the-repository)
2. [Homelab Network Diagram](#homelab-network-diagram)
3. [Network Configuration](#network-configuration)
4. [Homelab Infrastructure](#homelab-infrastructure)
    * [Hardware](#hardware)
    * [Guest Provisioning](#guest-provisioning)
    * [Shared NFS Storage](#shared-nfs-storage)
    * [Backup](#backup)
    * [Kubernetes Cluster Configuration](#kubernetes-cluster-configuration)
5. [Deployment](#deployment)
    * [Packer: Deploy VMs](#packer-deploy-vms)
    * [Ansible: Configure Homelab Servers](#ansible-configure-homelab-servers)
    * [Terraform: Deploy Kubernetes Resources](#terraform-deploy-kubernetes-resources)
6. [Stargazers Over Time](#stargazers-over-time)

# Content of the Repository

* [`ansible`](./ansible/README.md) - Ansible playbooks to deploy Kubernetes homelab.
* [`charts`](./charts/) - Kubernetes resources to be deployed using Helm.
* [`cka`](./cka/README.md) - CKA study notes.
* [`ckad`](./ckad/README.md) - CKAD study notes.
* [`packer`](./packer/README.md) - Packer docs.
* [`terraform`](./terraform/README.md) - configuration files to manage Kubernetes resources with Terraform.

# Homelab Network Diagram

![Homelab Network Diagram](./images/kubernetes-homelab-diagram-single-node.png)

# Network Configuration

Network is configured as follows:

* LAN: `10.11.1.0/24`.
* Gateway: `10.11.1.1`.
* DNS/DHCP/NTP/SMTP server: `10.11.1.2`.
* DNS ad-blocker server: `10.11.1.3`.
* Managed switch: `10.11.1.4` currently no special config but a couple of VLANs to separate homelab devices from the rest of the home network.
* PXE boot storage server: `10.11.1.5`.
* DNS private zone: `hl.test` (a reserved top level DNS name for testing, see [rfc2606](https://datatracker.ietf.org/doc/html/rfc2606#section-2)).
* DHCP: range `10.11.1.140-10.11.1.149`.

Hostnames and their IP addresses:

| Hostname          | IP Address   | Information                                   | OS          |
|:------------------|:-------------|:----------------------------------------------|:------------|
| mikrotik.hl.test  | 10.11.1.1    | Mikrotik L009UiGS-2HaxD router                | RouterOS 7  |
| dns1.hl.test      | 10.11.1.2    | DNS, DHCP, NTP, SMTP server (VM)              | Rocky 9     |
| dns2.hl.test      | 10.11.1.3    | Raspberry Pi 1 Model B Pi-hole DNS ad blocker | Raspbian 12 |
| switch.hl.test    | 10.11.1.4    | Netgear GS308E managed switch                 | V1.00.11EN  |
| storage1.hl.test  | 10.11.1.5    | PXE boot storage server                       | Rocky 9     |
| kvm1.hl.test      | 10.11.1.21   | KVM hypervisor                                | Rocky 9     |
| srv31.hl.test     | 10.11.1.31   | Kubernetes control plane (VM)                 | Rocky 9     |
| srv32.hl.test     | 10.11.1.32   | Kubernetes worker node (VM)                   | Rocky 9     |

# Homelab Infrastructure

This repository was originally used for a highly available Kubernetes homelab running across three KVM hypervisors. That design made sense when I maintained on-premises Kubernetes servers and needed a place to test HA behaviour, control-plane failure scenarios and cluster upgrades.

My requirements have since changed. I now run Kubernetes primarily as managed Cloud services (e.g. AWS EKS) that provide high availability. The homelab remains useful, but mainly as a lightweight test environment for Kubernetes components and platform tooling such as Istio, Prometheus, Grafana, Loki and various other services.

Maintaining a highly available homelab for that purpose is no longer viable as the operational overhead outweighs the benefit. The current code therefore targets a single-node Kubernetes deployment, which is sufficient for testing software versions and upgrade paths.

The repository name remains `kubernetes-homelab`, but the implementation is now intentionally single-node. The former HA version is retained under the `ha-homelab-final` Git tag.

## Hardware

Commodity hardware is used to keep cost to a minimum.

| Hostname             | CPU Cores | RAM         | Storage     | OS          | Vendor                 |
| -------------------- | --------- | ----------- | ----------- | ----------- | ---------------------- |
| mikrotik.hl.test     | 1         | 128MB       | 128MB       | RouterOS 7  | Mikrotik               |
| dns2.hl.test         | 1         | 512MB       | 8GB SD card | Raspbian 12 | Raspberry Pi 1 Model B |
| storage1.hl.test     | 8         | 24GB        | 120GB SSD   | Rocky 9     | Dell                   |
| kvm1.hl.test         | 8         | 32GB        | 120GB SSD   | Rocky 9     | Dell                   |

Hypervisor `kvm1` has the following additional drives:

* 240GB SSD mounted on `/var/lib/libvirt`.
* 240GB SSD mounted on `/mnt/nfs`.

## Guest Provisioning

PXE boot is used to provision `kvm1` physical host.

![Homelab PXE Boot](./images/homelab-pxe-boot-menu.png)

Virtual machines `dns1`, `srv31` and `srv32` are provisioned and deployed using [Packer](./packer/README.md).

![KVM Hosts](./images/virt-manager-kvm-hosts-provisioned.png)

## Shared NFS Storage

A generic NFS server is used to provide persistent volume claims (PVC) to Kubernetes pods. See Ansible role [hl.nfs-server](./ansible/roles/hl.nfs-server/).

## Backup

Homelab is defined as Infrastructure as Code (IaC). This means that it is rebuilt from code using Packer, Ansible and Terraform. Persistent application data is stored separately on the NFS server hosted on `kvm1` and backed up independently.

## Kubernetes Cluster Configuration

| Component     | Software   |
|:--------------|:-----------|
| CNI           | Calico     |
| CRI           | Containerd |
| DNS           | CoreDNS    |
| Load Balancer | MetalLB    |
| Service Mesh  | Istio      |

# Deployment

The deployment section assumes that the physical homelab environment has been provisioned.

## Packer: Deploy VMs

See [`packer/README.md`](./packer/README.md).

Use this to deploy `srv31` and `srv32` servers with Packer.

## Ansible: Configure Homelab Servers

See [`ansible/README.md`](./ansible/README.md).

Use this to set up a Kubernetes cluster with Ansible.

## Terraform: Deploy Kubernetes Resources

See [`terraform/README.md`](./terraform/README.md).

Use this to deploy Kubernetes resources with Terraform.

## Stargazers Over Time

[![Stargazers over time](https://starchart.cc/lisenet/kubernetes-homelab.svg)](https://starchart.cc/lisenet/kubernetes-homelab)

