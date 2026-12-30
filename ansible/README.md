[[Back to Index Page](../README.md)]

# Ansible

Ansible infrastructure for my homelab.

## Version Table

Software versions used by this repository:

| Package        | Version  |
| -------------- | -------- |
| ansible        | 15.1.0   |
| ansible-core   | 2.22     |
| ansible-lint   | 26.11.1  |
| python         | 3.14     |

## Install Ansible

This repository uses Python 3.14 on Ansible control node.

Install required packages on Rocky Linux 9:

```bash
sudo yum install -y python3.14 python3.14-pip
```

Use `pip` in your selected Python environment to install Ansible package for the current user:

```bash
TMPDIR="${HOME}/tmp" python3.14 -m pip install --user ansible==15.1.0 ansible-lint==26.11.1 passlib
```

Configure pre-commit hook to run Ansible lint. Add the following commands to `.git/hooks/pre-commit`:

```bash
git diff --cached --name-only --diff-filter=ACM | grep -E "ansible/.*\.(yml|yaml)" | while read -r staged_file
do
  ansible-lint --config-file ansible/.ansible-lint "${staged_file}"
done
```

Make the hook executable:

```bash
chmod 0755 .git/hooks/pre-commit
```

## Passwordless SSH Authentication

User password for PXE boot Kickstart file is set to `packer`.

Servers built with Kickstart/Packer have root SSH keys pre-configured. If that is not the case, then see below.

Configure passwordless root SSH authentication from the device where Ansible is installed (e.g. `storage1`):

```bash
ssh-copy-id -f -i ./roles/hl.users/files/id_rsa_root.pub root@10.11.1.31
ssh-copy-id -f -i ./roles/hl.users/files/id_rsa_root.pub root@10.11.1.32
```

## Set Ansible User Password

Create a file `vault.key` to store your Ansible Vault secret (see `ansible.cfg` for vault_password_file). Use Ansible Vault to create an encrypted file `./roles/hl.users/defaults/secure.yml` to store your user password:

```bash
ansible-vault create ./roles/hl.users/defaults/secure.yml
```

The variable for user password is `user_password`.

## Configuration with Ansible

### Configure Storage1 PXE Host

```bash
ansible-playbook ./playbooks/configure-host-storage1.yml
```

### Configure KVM1 Host

```bash
ansible-playbook ./playbooks/configure-host-kvm1.yml
```

### Configure DNS Hosts

```bash
ansible-playbook ./playbooks/configure-host-dns1.yml
ansible-playbook ./playbooks/configure-host-dns2.yml
```

### Configure Kubernetes Hosts

Prepare Kubernetes hosts for cluster deployment:

```bash
ansible-playbook ./playbooks/configure-host-k8s.yml
```

Configure Kubernetes cluster service for the first time:

```bash
ansible-playbook ./playbooks/configure-service-k8s-kubeadm-cluster.yml
```

Then proceed to [Terraform section](../terraform/README.md) to configure Kubernetes services.
