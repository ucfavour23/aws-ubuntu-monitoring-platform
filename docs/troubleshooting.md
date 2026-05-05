# Troubleshooting and Incident Recovery

## ALB Shows Unhealthy Targets

Check these areas first:

- Confirm the Auto Scaling Group has launched instances.
- Confirm instance security group ingress allows port `3000` from the ALB security group.
- Review EC2 system logs for `user_data.sh` failures.
- SSH to an instance from an approved CIDR and run:

```bash
systemctl status ubuntu-monitoring-platform
journalctl -u ubuntu-monitoring-platform --no-pager -n 100
curl http://localhost:3000/health
```

Recovery action:

```bash
sudo systemctl restart ubuntu-monitoring-platform
```

If bootstrap failed, terminate the instance and let the Auto Scaling Group replace it after correcting Terraform or user data.

## Application Not Reachable Through ALB

Validate:

- ALB listener exists on port `80`.
- Target group uses HTTP port `3000`.
- Public subnets are associated with the public route table.
- Route table has `0.0.0.0/0` through the Internet Gateway.
- ALB security group allows inbound HTTP from `0.0.0.0/0`.

Useful command:

```bash
terraform output application_url
```

## CloudWatch CPU Alarm Does Not Notify

The alarm is created even when no SNS topic is provided. Notification actions are only attached when `sns_topic_arn` is set.

Validate:

- The SNS topic ARN is in the same region as the alarm.
- SNS subscriptions are confirmed.
- The IAM identity running Terraform can configure CloudWatch alarm actions.

## Incident Recovery Workflow

1. Confirm whether the issue is load balancer, instance health, application process, or AWS capacity.
2. Check ALB target health and CloudWatch metrics.
3. Inspect systemd and cloud-init logs on an affected instance.
4. Restart the service if the application process failed.
5. Replace failed instances through the Auto Scaling Group when recovery is faster than repair.
6. Apply Terraform fixes only after identifying the infrastructure drift or configuration issue.

## Useful Logs on Ubuntu

```bash
sudo tail -n 100 /var/log/cloud-init-output.log
sudo journalctl -u ubuntu-monitoring-platform --no-pager -n 100
sudo systemctl status ubuntu-monitoring-platform
```
