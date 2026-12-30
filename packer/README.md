[[Back to Index Page](../README.md)]

# Packer

Packer is a tool that enables us to create identical machine images for multiple platforms from a single source template.

## Why Packer?

Deploying KVM guests with Packer-built images takes less time than provisioning servers using PXE boot.

PXE is still used to provision physical hosts (KVM hypervisors).

## How is Packer configured?

See Ansible role [hl.packer](../ansible/roles/hl.packer/).

## Build Images with Qemu Packer Builder

On `kvm1`, run the following:

```bash
cd /opt/packer/
PACKER_LOG=1 sudo /usr/local/bin/packer build ./rocky9.json
```

## Monitoring Build Process

Packer uses VNC, therefore we can check its window with a VNC client. However, since we are using Packer on a remote `kvm1` server where we can't access VNC directly, we need to use SSH port forwarding first.

```bash
ssh -L 5934:127.0.0.1:5934 root@10.11.1.21
```

Then:

```bash
vncviewer -shared 127.0.0.1:5934
```

Note that the VNC port may be different.

## Provision Kubernetes Servers

```bash
sudo cp --sparse=always /var/lib/libvirt/images/packer-rocky9.qcow2 /var/lib/libvirt/images/srv31.qcow2
sudo cp --sparse=always /var/lib/libvirt/images/packer-rocky9.qcow2 /var/lib/libvirt/images/srv32.qcow2
```

```bash
sudo virt-install \
  --name srv31-control \
  --network bridge=br0,model=virtio,mac=C0:FF:EE:D0:5E:31 \
  --disk path=/var/lib/libvirt/images/srv31.qcow2,size=32 \
  --ram 4096 \
  --vcpus 2 \
  --os-variant rocky9 \
  --sound none \
  --rng /dev/urandom \
  --virt-type kvm \
  --import \
  --wait 0

sudo virt-install \
  --name srv32-worker \
  --network bridge=br0,model=virtio,mac=C0:FF:EE:D0:5E:32 \
  --disk path=/var/lib/libvirt/images/srv32.qcow2,size=32 \
  --ram 16384 \
  --vcpus 4 \
  --os-variant rocky9 \
  --sound none \
  --rng /dev/urandom \
  --virt-type kvm \
  --import \
  --wait 0
```

Then proceed to [Ansible section](../ansible/README.md) to configure Kubernetes hosts.
