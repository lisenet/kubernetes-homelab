[[Back to Index Page](../README.md)]

# Terraform

Manage Kubernetes resources with Terraform.

## Install Terraform and AWS CLI Packages

Install on `storage1` host:

```bash
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
sudo yum install -y terraform
```

```bash
curl -sSfL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo yum install -y unzip
unzip ./awscliv2.zip && rm -f ./awscliv2.zip
sudo ./aws/install --update
aws configure
```

## Configure AWS S3 and DynamoDB for Remote State Files

See configuration instructions here:

https://www.lisenet.com/2020/terraform-with-aws-s3-and-dynamodb-for-remote-state-files/

See required IAM account permissions [terraform-aws-iam-permissions.json](../images/terraform-aws-iam-permissions.json).

# Deployment

## Configure Cluster Access

On `storage1` server, run the following:

```bash
mkdir -p ~/.kube
scp root@srv31.hl.test:/etc/kubernetes/admin.conf ~/.kube/config
```

## Apply Terraform Configuration

Deploy this in order.

```bash
cd ./resources-networking/
terraform init -upgrade && terraform apply
```

```bash
cd ./resources-mesh/
terraform init -upgrade && terraform apply
```

```bash
cd ./resources-monitoring/
terraform init -upgrade && terraform apply
```
