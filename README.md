# AWS Cloud Security Lab

This internship project tests whether a public web application can accept traffic through an Application Load Balancer (ALB) while rejecting direct access to its EC2 server. A regional AWS WAF rule blocks a harmless test path. CloudWatch records the event and triggers an Amazon SNS notification.

**Results from 1 January 2027** · Seven of eight acceptance tests passed. The alarm reached SNS, but email delivery was unverified. All three stacks and the SNS topic were removed after testing.

[Lab guide (Word)](AWS_Cloud_Security_Lab_Guide.docx) · [Internship report (Word)](AWS_Cloud_Security_Internship_Report.docx) · [Test results](test-results.md) · [Redacted evidence](evidence.md) · [Cleanup record](cost-and-cleanup.md)

## Architecture

![Browser traffic enters the load balancer protected by WAF. Only the load balancer can reach EC2 on port 80. CloudWatch sends alarms to SNS.](architecture.svg)

| Stack | What it creates | Source |
| --- | --- | --- |
| `csl-network` | A VPC in Mumbai with two public and two private subnets across two Availability Zones, an internet gateway and two security groups | [network.yaml](network.yaml) |
| `csl-service` | Amazon Linux 2023, Apache, an EC2 role, an ALB, a regional web ACL and WAF logging | [service.yaml](service.yaml) |
| `csl-monitoring` | VPC flow logs, a delivery role, an eight-widget dashboard and two alarms | [monitoring.yaml](monitoring.yaml) |

The EC2 instance uses a public IPv4 address to install Apache. Its security group accepts TCP 80 only from the ALB security group. The private subnets have local routes only. The instance requires IMDSv2 and uses an encrypted root volume. No SSH port is open.

The [IAM exercise](iam-audit.md) tested a [standalone read-only policy](csl-audit-policy.json). The EC2 role does not receive this policy. The [startup script](user-data.sh) is embedded in the service template. Keep both copies in sync when editing.

## Reproduce the lab

> **Cost and scope** — This creates billable infrastructure and an internet-facing HTTP endpoint. Use an authorized sandbox with temporary credentials. Set budget alerts first. The original USD 5 budget did not cap spending. Use only synthetic data. The single server and HTTP listener are for a short demonstration.

Run the commands from the repository root in Bash with AWS CLI v2, Python 3 and curl. Review the templates and IAM permissions before deploying. Use a fresh environment where the stack names, role, topic, log groups and other named resources are available. The scripts create new stacks and do not update existing ones.

### 1. Select the account and validate the templates

```bash
export AWS_REGION=ap-south-1
export AWS_DEFAULT_REGION="$AWS_REGION"
export AWS_PAGER=""
aws sts get-caller-identity
for template in network.yaml service.yaml monitoring.yaml; do
  aws cloudformation validate-template --template-body "file://$template"
done
```

Check the account locally and keep the identity output private. Stop if any validation fails.

### 2. Configure the notification recipient

Create the standard SNS topic separately from CloudFormation. Keep this shell open for the later commands.

```bash
topic=$(aws sns create-topic --name csl-alerts \
  --tags Key=Project,Value=CloudSecurityLab Key=Environment,Value=Lab \
  --query TopicArn --output text)
read -r -p 'Alert email address: ' alert_email
aws sns subscribe --topic-arn "$topic" --protocol email \
  --notification-endpoint "$alert_email"
unset alert_email
```

Follow the confirmation link in the newest AWS email. Verify that the confirmed count is at least one before testing alerts.

```bash
aws sns get-topic-attributes --topic-arn "$topic" \
  --query 'Attributes.[SubscriptionsConfirmed,SubscriptionsPending]'
```

### 3. Deploy in dependency order

Each script reads outputs from the preceding stack. Run each pair only after the previous step succeeds. The service creates a named IAM role, and monitoring creates a log delivery role.

```bash
aws cloudformation create-stack --stack-name csl-network \
  --template-body file://network.yaml \
  --tags Key=Project,Value=CloudSecurityLab Key=Environment,Value=Lab &&
aws cloudformation wait stack-create-complete --stack-name csl-network

bash deploy-service.sh &&
aws cloudformation wait stack-create-complete --stack-name csl-service

bash deploy-monitoring.sh &&
aws cloudformation wait stack-create-complete --stack-name csl-monitoring
```

If a waiter fails, inspect the stack events before continuing. Apache can still be installing when the stack completes. An initial HTTP 502 during this run cleared once installation and target health checks finished.

### 4. Verify the service and alerts

Run `bash verify.sh` to print the target state, home page and direct-access result. Once the target is healthy and the `csl-blocked` alarm is OK, run `bash verify.sh block` to repeat those checks and request the benign test path. Compare the printed output with the table. The script does not grade the results automatically.

| Check | Expected result |
| --- | --- |
| ALB home page | HTTP 200 and `Cloud Security Lab OK` |
| Direct EC2 HTTP | Timeout while the ALB is healthy |
| ALB path `/lab-block-test` | HTTP 403 from the exact-match WAF rule |
| CloudWatch | A BLOCK event in `aws-waf-logs-csl` and a rise in `BlockedRequests` on `csl-dashboard` |
| SNS | Alarm changes from OK to ALARM and a matching email arrives |

The custom rule blocks requests. The AWS managed common rule group runs in Count mode. The WAF alarm triggers on one block in five minutes. The healthy-host alarm triggers below one healthy target for two consecutive minutes. Both log groups retain data for one day. Save redacted evidence before cleanup.

## Remove the deployment

Confirm the account, region and ownership of all three stacks. The following commands delete the application and its logs. Run them only for your own lab. Stop on a failed deletion and check stack events.

```bash
for stack in csl-monitoring csl-service csl-network; do
  aws cloudformation delete-stack --stack-name "$stack" || break
  aws cloudformation wait stack-delete-complete --stack-name "$stack" || break
done
```

After all three deletions succeed, remove the dedicated topic with `aws sns delete-topic --topic-arn "${topic:?Check the lab topic ARN first}"`. Keep the budget alerts. Follow the [cleanup checklist](cost-and-cleanup.md) to check for residual resources and delayed charges.

## Project files

- [Service deployment](deploy-service.sh) and [monitoring deployment](deploy-monitoring.sh) pass CloudFormation outputs between stacks.
- [Verification script](verify.sh) resolves the current lab endpoint from stack outputs.
- [Graphviz source](architecture.dot) generates the diagram with `dot -Tsvg architecture.dot -o architecture.svg`.
- [Evidence](evidence.md) consolidates the [redacted text records](screenshots/) referenced by the Word report. Keep credentials, raw reports and account-specific inventories outside the repository.
