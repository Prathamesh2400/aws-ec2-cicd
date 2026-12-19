# CI/CD Deployment to AWS EC2

A Terraform and Docker project that sets up a CI/CD pipeline for deploying a containerized application to AWS EC2.

## Architecture

The project uses:
- Docker for containerization
- EC2 instances for hosting
- Terraform for infrastructure as code
- CI/CD pipeline for automated deployment

## Prerequisites

- Terraform 1.6 or newer
- AWS CLI v2
- Docker
- An AWS account and IAM credentials

## Deploy

From this directory:

```
cd infra
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## Cleanup

```
cd infra
terraform destroy
```
