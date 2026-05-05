# Deployment Guide

## 1. Configure AWS Access

Authenticate with AWS using the AWS CLI, environment variables, AWS SSO, or an approved CI/CD identity. Do not store AWS access keys in this repository.

Confirm the active caller:

```bash
aws sts get-caller-identity
```

## 2. Review Terraform Variables

The default deployment targets `us-east-1` and creates two public subnets. Review [terraform/variables.tf](../terraform/variables.tf) before deploying.

Important variables:

- `aws_region`: Defaults to `us-east-1`.
- `instance_type`: Defaults to `t3.micro`.
- `asg_desired_capacity`: Defaults to `2`.
- `sns_topic_arn`: Optional existing SNS topic ARN for CloudWatch notifications.
- `ssh_allowed_cidr`: Restrict this to a trusted IP range for real environments.
- `key_name`: Optional existing EC2 key pair name for SSH-based break-glass access.

## 3. Initialize Terraform

```bash
cd terraform
terraform init
```

## 4. Validate and Plan

```bash
terraform fmt
terraform validate
terraform plan
```

Review the plan carefully. It should include a VPC, two public subnets, Internet Gateway, route table, security groups, launch template, Auto Scaling Group, ALB, target group, listener, and CloudWatch alarm.

## 5. Apply

```bash
terraform apply
```

Approve the plan when ready. Instance bootstrap can take a few minutes because Ubuntu installs Node.js and starts the systemd service.

## 6. Verify the Application

Get the ALB URL:

```bash
terraform output application_url
```

Test the routes:

```bash
curl http://ALB_DNS_NAME/
curl http://ALB_DNS_NAME/health
```

Expected health response:

```json
{
  "status": "healthy",
  "service": "ubuntu-monitoring-platform"
}
```

## 7. Enable Alarm Notifications

Create or select an SNS topic outside this project, subscribe the support team, then pass the ARN:

```bash
terraform apply -var="sns_topic_arn=arn:aws:sns:us-east-1:123456789012:support-alerts"
```

## 8. Destroy

```bash
terraform destroy
```
