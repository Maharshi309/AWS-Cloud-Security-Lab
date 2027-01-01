# Redacted lab evidence

The headings below group the original text records by test area. Times use UTC unless a numeric offset is shown.

## Routing

`screenshots/8/T01.txt`

```text
2027-01-01 05:13 UTC | EC2 DescribeRouteTables
Stack csl-network, table csl-private-rt, ap-south-1
Associations: 2
Routes: 10.20.0.0/16 local
```

## Policy simulation

`screenshots/6/T03.txt`

```text
2027-01-01 05:08 UTC | AWS IAM SimulateCustomPolicy
Input: csl-audit-policy.json alone
ec2:DescribeVpcs       allowed
ec2:TerminateInstances implicitDeny
AWS Access Analyzer ValidatePolicy (IDENTITY_POLICY) findings: []
```

## CloudTrail

`screenshots/6/cloudtrail.txt`

```text
2027-01-01T05:29:32+00:00
2027-01-01T10:42:06+05:30 CreateSecurityGroup csl-alb-sg
2027-01-01T10:42:04+05:30 CreateSecurityGroup csl-web-sg
2027-01-01T10:43:19+05:30 CreateRole csl-ec2-role (global IAM event)
```

## HTTP checks

`screenshots/15/http.txt`

```text
2027-01-01 05:19 UTC | Mumbai | bash verify.sh block
ALB GET / -> HTTP 200, Cloud Security Lab OK
Direct origin GET / -> no response, curl 28 after 6 seconds
ALB GET /lab-block-test -> HTTP 403
The target was still recovering from startup at this point.
2027-01-01 05:21 UTC | AWS ELBv2 target-in-service waiter completed successfully
ALB GET / -> HTTP 200, Cloud Security Lab OK
EC2 checks: running t3.micro, IMDSv2 required, encrypted 8 GiB root volume.
```

## Monitoring

`screenshots/7/monitoring.txt`

```text
2027-01-01 05:19 UTC | ap-south-1
CloudWatch GetDashboard confirmed eight widgets on csl-dashboard.
WAF filter on BLOCK and /lab-block-test returned one matching event.
VPC flow logs reported ACTIVE and SUCCESS. A sample contained 50 ACCEPT and 47 REJECT records.
Both log groups use one-day retention.
2027-01-01 05:20 UTC | CloudWatch GetMetricStatistics
AWS/WAFV2 BlockedRequests, WebACL=csl-waf, Rule=ALL, Region=ap-south-1
Dashboard period 300s, Sum 1.0.
05:20:42 UTC | csl-blocked changed from OK to ALARM.
Alarm history confirmed successful SNS action. Subscription was pending at test time. Email receipt unverified.
05:24 UTC | csl-healthy-hosts recovered to OK. Minimum healthy host count was 1 for three consecutive one-minute periods.
2027-01-01T05:35:44+00:00 | SNS confirmed subscribers 0, csl-blocked OK, GET /lab-block-test HTTP 403
2027-01-01T05:37:04+00:00 | csl-blocked ALARM at 2027-01-01T11:06:42.030000+05:30
Confirmed: 0 Pending: 1
Successful alarm actions to csl-alerts: 1
NumberOfMessagesPublished 1.0
NumberOfNotificationsDelivered no datapoints yet
NumberOfNotificationsFailed no datapoints yet
```

## Cleanup

`screenshots/7/T08.txt`

```text
2027-01-01T05:37:17+00:00 csl-monitoring deletion requested
2027-01-01T05:37:43+00:00 csl-monitoring DELETE_COMPLETE
2027-01-01T05:37:45+00:00 csl-service deletion requested
2027-01-01T05:39:03+00:00 csl-service DELETE_COMPLETE
2027-01-01T05:39:06+00:00 csl-network deletion requested
2027-01-01T05:39:32+00:00 csl-network DELETE_COMPLETE
2027-01-01T05:39:33+00:00 csl-alerts deletion requested
2027-01-01T05:39:41+00:00 describe-volumes 0
2027-01-01T05:39:43+00:00 describe-snapshots 0
2027-01-01T05:39:44+00:00 describe-network-interfaces 0
2027-01-01T05:39:45+00:00 describe-vpcs 0
2027-01-01T05:39:46+00:00 describe-flow-logs 0
2027-01-01T05:39:47+00:00 Nonterminated lab instances 0
2027-01-01T05:39:49+00:00 describe-load-balancers 0
2027-01-01T05:39:50+00:00 describe-target-groups 0
2027-01-01T05:39:56+00:00 list-web-acls 0
2027-01-01T05:39:57+00:00 describe-log-groups 0
2027-01-01T05:39:58+00:00 describe-alarms 0
2027-01-01T05:39:59+00:00 list-dashboards 0
2027-01-01T05:40:00+00:00 list-topics 0
2027-01-01T05:40:01+00:00 list-subscriptions 1
2027-01-01T05:40:02+00:00 Tagged Elastic IPs 0
2027-01-01 05:40 UTC | One pending email subscription record remained for the deleted topic. No active subscriber or topic remained.
The tag index still listed an instance, subnet and flow log. Direct EC2 checks showed the instance terminated, zero tagged subnets, zero tagged security groups, no tagged volumes and no tagged flow logs.
Budget csl-monthly retained at USD 5 per month with three notifications. Actual account spend reported USD 0.00 at verification. Delayed charges may still post.
```
