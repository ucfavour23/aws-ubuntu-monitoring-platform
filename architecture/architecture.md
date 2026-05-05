# Architecture

## Overview

The Ubuntu Monitoring Platform is a highly available AWS reference deployment for a Node.js support application. It uses Terraform to provision network, compute, load balancing, health checking, and monitoring resources.

## Components

- **VPC**: Isolated network boundary for the platform.
- **Public subnets**: Two subnets across separate Availability Zones for ALB and EC2 placement.
- **Internet Gateway**: Enables public internet access.
- **Route table**: Sends public subnet outbound traffic to the Internet Gateway.
- **Application Load Balancer**: Receives HTTP traffic and distributes requests.
- **Target group**: Tracks instance health on `/health`.
- **Launch Template**: Defines Ubuntu 22.04 EC2 instance configuration.
- **Auto Scaling Group**: Maintains desired instance capacity and replaces unhealthy instances.
- **CloudWatch alarm**: Monitors CPU utilization and optionally sends SNS notifications.
- **Node.js app**: Provides `/` and `/health` routes on port `3000`.

## Request Path

```text
Internet
  -> Application Load Balancer :80
  -> Target Group :3000
  -> Ubuntu EC2 instances
  -> Node.js monitoring app
```

## Health Check Path

```text
ALB target group -> GET /health -> HTTP 200 JSON response
```

## Recovery Model

The platform supports incident recovery through three layers:

1. ALB health checks stop traffic from reaching unhealthy instances.
2. Auto Scaling replaces failed or unhealthy instances.
3. CloudWatch alarms notify support engineers when CPU usage crosses the defined threshold.

## Production Hardening Notes

For stricter production environments, place instances in private subnets, terminate TLS with ACM, disable broad SSH access, add centralized logging, and manage access through AWS Systems Manager Session Manager.
