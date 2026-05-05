# AWS region for the monitoring platform deployment.
variable "aws_region" {
  description = "AWS region where the infrastructure will be deployed."
  type        = string
  default     = "us-east-1"
}

# Project name used to tag and name AWS resources.
variable "project_name" {
  description = "Name prefix for all resources created by this project."
  type        = string
  default     = "ubuntu-monitoring-platform"
}

# CIDR block for the application VPC.
variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

# Public subnet CIDR blocks distributed across two Availability Zones.
variable "public_subnet_cidrs" {
  description = "CIDR blocks for the two public subnets."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

# EC2 instance type used by the Auto Scaling launch template.
variable "instance_type" {
  description = "Instance type for Ubuntu EC2 instances."
  type        = string
  default     = "t3.micro"
}

# Desired number of application instances in the Auto Scaling Group.
variable "asg_desired_capacity" {
  description = "Desired number of EC2 instances."
  type        = number
  default     = 2
}

# Minimum number of application instances in the Auto Scaling Group.
variable "asg_min_size" {
  description = "Minimum number of EC2 instances."
  type        = number
  default     = 2
}

# Maximum number of application instances in the Auto Scaling Group.
variable "asg_max_size" {
  description = "Maximum number of EC2 instances."
  type        = number
  default     = 4
}

# Optional SSH CIDR. Keep this narrow in real environments.
variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH into instances. Use a trusted IP range only."
  type        = string
  default     = "0.0.0.0/0"
}

# Optional EC2 key pair name for SSH-based break-glass troubleshooting.
variable "key_name" {
  description = "Optional existing EC2 key pair name. Leave null to launch instances without SSH key access."
  type        = string
  default     = null
}

# Optional existing SNS topic ARN for CloudWatch alarm notifications.
variable "sns_topic_arn" {
  description = "Optional SNS topic ARN used by the CloudWatch CPU alarm."
  type        = string
  default     = ""
}
