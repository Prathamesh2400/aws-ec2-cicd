# CI/CD Deployment to AWS EC2 with GitHub Actions and Docker

A portfolio project that builds a small containerized web application, publishes the image to Amazon ECR, and deploys it to an EC2 instance through AWS Systems Manager (SSM). GitHub Actions authenticates to AWS using OIDC; no long-lived AWS access keys are stored in GitHub.

> This repository contains implementation templates. It is not a claim that the pipeline or AWS resources have already been deployed. Complete the setup and test it in your own AWS account before describing it as a live deployment.

## Architecture

```mermaid
flowchart LR
  DEV[Developer pushes to main] --> GA[GitHub Actions]
  GA -->|OIDC role assumption| IAM[AWS IAM role]
  GA -->|Build and push image| ECR[Amazon ECR]
  GA -->|SSM SendCommand| SSM[AWS Systems Manager]
  SSM --> EC2[EC2 Linux instance]
  EC2 -->|Pull image using instance role| ECR
  EC2 -->|Run container on port 80| WEB[Web application]
  USER[Browser] -->|HTTP demo endpoint| WEB
```

## Project structure

- `app/index.html` — sample static page served by Nginx.
- `Dockerfile` — packages the sample page into an Nginx container.
- `infra/` — Terraform for an ECR repository and an SSM-managed EC2 instance.
- `/.github/workflows/deploy.yml` — build, publish and deploy workflow.
- `.github/workflows/terraform.yml` — automated Terraform formatting and validation.

## Prerequisites

- AWS account and AWS CLI v2
- Terraform 1.6+
- GitHub repository with Actions enabled
- A VPC subnet with internet connectivity for the EC2 instance (public subnet for this simple demo)
- An IAM OIDC provider for `token.actions.githubusercontent.com` in the AWS account

## 1. Provision infrastructure

From the repository root, run these commands in `infra/`:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
# Review resources and costs before applying.
terraform apply tfplan
```

Provide `vpc_id` and `subnet_id` through a local `terraform.tfvars` file. Do not commit that file. The instance is managed through SSM and does not require an inbound SSH rule. The demo exposes HTTP port 80 to the CIDR configured by `allowed_http_cidr`.

Record the Terraform outputs:
- `ecr_repository_url`
- `instance_id`
- `aws_region`

## 2. Configure GitHub Actions OIDC

Create an IAM role trusted by your GitHub repository. The role trust policy should restrict the subject to this repository and the intended branch, for example:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"},
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
        "token.actions.githubusercontent.com:sub": "repo:Prathamesh2400/aws-ec2-cicd:ref:refs/heads/main"
      }
    }
  }]
}
```

Attach a least-privilege deployment policy allowing ECR authentication and image upload to this project's repository, plus `ssm:SendCommand` for the target instance and `ssm:GetCommandInvocation` to inspect deployment status. Scope resources to the ECR repository, target EC2 instance and required SSM document wherever AWS supports resource-level permissions. ECR authorization-token retrieval requires `Resource: "*"`.

## 3. Configure repository variables

In GitHub repository Settings → Secrets and variables → Actions, add:

**Variable**
- `AWS_REGION` — same region used by Terraform.
- `ECR_REPOSITORY_URL` — Terraform output `ecr_repository_url`.
- `EC2_INSTANCE_ID` — Terraform output `instance_id`.

**Secret**
- `AWS_ROLE_TO_ASSUME` — ARN of the GitHub OIDC deployment role.

No AWS access key or secret key is required.

## 4. Deploy

Push a change to `main` or run the workflow manually. GitHub Actions builds the Docker image, tags it with the commit SHA, pushes it to ECR, and asks SSM to pull and restart the container on EC2.

Open the EC2 public IP in a browser after the workflow succeeds. Confirm the SSM command completed successfully and the application responds.

## Security and cost notes

- Use GitHub OIDC rather than long-lived AWS keys.
- Keep the OIDC trust policy restricted to this repository and branch.
- Do not open SSH to the internet; use SSM Session Manager for administration.
- Restrict the HTTP CIDR for testing where practical. Add HTTPS through a load balancer and TLS certificate for a real service.
- EC2, ECR storage and public IPv4 can incur charges. Destroy resources after testing.
- This is a learning example, not a production deployment pattern.

## Cleanup

```bash
cd infra
terraform destroy
```

Delete unused ECR images if the repository is retained. Check the AWS console for remaining billable resources.

## Validation checklist

- [ ] Terraform formatting and validation pass
- [ ] EC2 instance appears as a managed SSM node
- [ ] GitHub Actions assumes the role through OIDC
- [ ] Docker image is published to ECR
- [ ] SSM deployment command succeeds
- [ ] Application responds on the EC2 endpoint
- [ ] No long-lived AWS credentials are stored in GitHub
