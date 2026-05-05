# NovaRetail AWS Monitoring Infrastructure

Terraform portfolio project for deploying a scalable, highly available AWS infrastructure for an internal monitoring application running on Ubuntu EC2 instances.

## Recruiter-Friendly Summary

NovaRetail, a fast-growing retail startup, needed a more reliable way to host its internal monitoring application as traffic increased across the engineering and operations teams. I designed and deployed an AWS infrastructure solution using Terraform that distributes traffic through an Application Load Balancer, maintains healthy Ubuntu EC2 capacity with an Auto Scaling Group, and uses CloudWatch alarms to detect sustained CPU pressure.

This project demonstrates practical cloud engineering skills across infrastructure as code, AWS networking, load balancing, auto scaling, health checks, monitoring, and operational troubleshooting.

## Real-World Scenario

NovaRetail's internal monitoring application was originally running with limited capacity and no automated recovery path. As the company grew, more internal users depended on the service to check system health and operational status. The business needed infrastructure that could:

- Serve traffic reliably during increased internal demand.
- Automatically distribute requests across multiple application servers.
- Detect unhealthy instances and remove them from rotation.
- Recover capacity without manual intervention.
- Provide CPU-based monitoring for early incident visibility.
- Be reproducible and reviewable through infrastructure as code.

As the Cloud Engineer for this project, I built a Terraform-managed AWS environment that provisions the network, compute, load balancing, scaling, and monitoring resources required for a production-style monitoring platform.

## Architecture Overview

The infrastructure is deployed into a custom AWS VPC with two public subnets across separate Availability Zones. An internet-facing Application Load Balancer receives HTTP traffic and forwards requests to healthy Ubuntu EC2 instances on port `3000`. The instances are launched from an EC2 Launch Template and managed by an Auto Scaling Group, which keeps the desired number of servers running and replaces unhealthy capacity.

The Application Load Balancer uses target group health checks against the `/health` endpoint. CloudWatch monitors average CPU utilization for the Auto Scaling Group and can notify an SNS topic when CPU remains above the configured threshold.

### Traffic Flow

1. A user opens the Application Load Balancer DNS name.
2. The ALB receives HTTP traffic on port `80`.
3. The ALB forwards traffic only to healthy EC2 targets on port `3000`.
4. Each Ubuntu EC2 instance runs the monitoring application installed through `user_data.sh`.
5. Target Group health checks continuously test `/health`.
6. CloudWatch evaluates CPU utilization for the Auto Scaling Group.
7. Auto Scaling maintains the desired capacity and replaces unhealthy instances.

### AWS Resources Provisioned

- Custom VPC with DNS support enabled.
- Two public subnets across separate Availability Zones.
- Internet Gateway and public route table.
- Security group for the Application Load Balancer.
- Security group for Ubuntu EC2 application instances.
- Ubuntu 22.04 EC2 Launch Template.
- Auto Scaling Group with desired, minimum, and maximum capacity.
- Application Load Balancer.
- ALB Target Group with `/health` checks.
- CloudWatch CPU utilization alarm.
- Optional SNS alarm notification integration.

## Tools Used

- AWS EC2
- AWS Application Load Balancer
- AWS Auto Scaling Group
- AWS CloudWatch
- AWS VPC, Subnets, Route Tables, and Internet Gateway
- AWS Security Groups
- Terraform
- Ubuntu Server 22.04 LTS
- Node.js
- Bash user data scripts
- Git and GitHub

## Repository Structure

```text
app/
  server.js
architecture/
  architecture.md
docs/
  deployment-guide.md
  troubleshooting.md
screenshots/
terraform/
  main.tf
  outputs.tf
  provider.tf
  user_data.sh
  variables.tf
README.md
.gitignore
```

## Deployment Steps

### Prerequisites

- Terraform `1.5.0` or newer.
- AWS CLI installed and authenticated locally.
- IAM permissions to create VPC, EC2, Elastic Load Balancing, Auto Scaling, CloudWatch, and related networking resources.
- An AWS account with enough service quota for the resources in this project.

Do not commit AWS credentials, access keys, secret keys, account-specific secrets, or local `.env` files to this repository.

### Deploy the Infrastructure

From the repository root:

```bash
cd terraform
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

After deployment, get the public application endpoint:

```bash
terraform output alb_dns_name
terraform output application_url
```

Open the `application_url` output in a browser, or test it from the terminal:

```bash
curl http://ALB_DNS_NAME/
curl http://ALB_DNS_NAME/health
```

### Optional Alarm Notifications

To connect the CloudWatch CPU alarm to an existing SNS topic, pass the topic ARN at apply time:

```bash
terraform apply -var="sns_topic_arn=arn:aws:sns:us-east-1:<account-id>:<topic-name>"
```

Use local environment variables, ignored `.tfvars` files, or a secure deployment secret store for environment-specific values.

### Destroy the Infrastructure

When finished testing, destroy the AWS resources to avoid unnecessary charges:

```bash
cd terraform
terraform destroy
```

Review the destroy plan before approving.

## Screenshots

Add deployment screenshots to the `screenshots/` folder using the names below so they render correctly on GitHub:

![Terraform Apply Output](screenshots/terraform-apply.png)

![Application Load Balancer DNS](screenshots/alb-dns.png)

![Healthy Target Group Checks](screenshots/target-group-health-checks.png)

![CloudWatch CPU Alarm](screenshots/cloudwatch-cpu-alarm.png)

![Monitoring Application Health Endpoint](screenshots/health-endpoint.png)

## Troubleshooting

### Terraform Initialization Fails

- Confirm Terraform is installed and available in your terminal.
- Run commands from the `terraform/` directory.
- Delete only local provider artifacts if needed, then rerun `terraform init`. Do not delete Terraform configuration files.

### AWS Authentication Fails

- Run `aws sts get-caller-identity` to confirm your AWS CLI session works.
- Verify your AWS profile has permissions for EC2, VPC, ELB, Auto Scaling, and CloudWatch.
- Do not hardcode AWS credentials in Terraform files.

### ALB URL Does Not Load

- Wait a few minutes after `terraform apply`; EC2 user data needs time to install and start the app.
- Confirm the Auto Scaling Group launched instances successfully.
- Confirm the Target Group shows healthy registered targets.
- Check that the ALB security group allows inbound HTTP traffic on port `80`.

### Targets Are Unhealthy

- Confirm the application is listening on port `3000`.
- Confirm the Target Group health check path is `/health`.
- Check EC2 system logs for user data or package installation errors.
- Confirm the EC2 security group allows traffic from the ALB security group to port `3000`.

### CloudWatch Alarm Does Not Notify

- Confirm `sns_topic_arn` was provided if notifications are required.
- Confirm the SNS topic exists in the same AWS account and expected region.
- Confirm the email or endpoint subscription is confirmed.
- Remember that the alarm triggers only after CPU exceeds the threshold for the configured evaluation periods.

More operational notes are available in [docs/troubleshooting.md](docs/troubleshooting.md).

## Future Improvements

- Add HTTPS using AWS Certificate Manager and an ALB HTTPS listener.
- Move EC2 instances into private subnets and use NAT Gateway for outbound updates.
- Add CloudWatch Logs for application and system logs.
- Add Auto Scaling policies based on CPU utilization or ALB request count.
- Replace SSH troubleshooting with AWS Systems Manager Session Manager.
- Add Terraform remote state with state locking.
- Add CI checks for `terraform fmt` and `terraform validate`.
- Add an architecture diagram to the `architecture/` or `screenshots/` folder.

## Project Outcome

This project shows how Terraform can be used to build a repeatable AWS foundation for a growing company's internal application. The final infrastructure improves availability through load balancing, supports recovery through Auto Scaling, monitors server pressure with CloudWatch, and keeps the deployment process documented for future engineers.
