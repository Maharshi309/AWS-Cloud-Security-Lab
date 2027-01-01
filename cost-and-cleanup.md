# Cost controls and cleanup

On 1 January 2027, AWS confirmed csl-monthly, an account-wide USD 5 monthly cost budget. Actual spend alerts are configured above USD 4 and USD 5, with a forecast alert above USD 5. Alerts do not cap spending. The account uses a paid plan. Available credits were not verified.

Check credits and estimate Mumbai usage in the [AWS calculator](https://calculator.aws/). Include EC2, EBS, [IPv4](https://aws.amazon.com/vpc/pricing/), [ALB](https://aws.amazon.com/elasticloadbalancing/pricing/), [WAF](https://aws.amazon.com/waf/pricing/), logs, dashboard, alarms and SNS. Avoid NAT gateways and premium rule groups.

## After saving redacted evidence

For the CloudFormation deployment, delete csl-monitoring first, then csl-service, then csl-network in Mumbai. Wait for each deletion to complete before proceeding. Separately remove the lab SNS subscription and csl-alerts topic. Keep csl-monthly. Use the checklist below to verify removal.

- [x] Disable WAF logging, disassociate and delete the lab ACL.
- [x] Delete the ALB and target group. Terminate the instance. Verify root volume deletion and check lab snapshots.
- [x] Delete alarms, dashboard, SNS topic, flow logs and lab log groups.
- [x] Remove lab-only profiles, roles, policies and analyzers. Preserve shared controls.
- [x] After network dependencies clear, delete the csl-network stack. Check for leftover interfaces, public addresses and tagged resources.
- [x] Retain budget alerts.
- [ ] Review billing after delayed charges post.

All three stacks reported DELETE_COMPLETE by 05:39:32 UTC on 1 January 2027. The SNS topic was removed. One pending email record remained listed without an active topic or confirmed subscription. At 05:40 UTC the direct service checks found no remaining billable lab resources. AWS Budgets reported USD 0.00 in account spending at that time. Final cost is unknown because usage can post later. See the [verification log](evidence.md#cleanup).

## Deployment record

On 1 January 2027 all three stacks reached CREATE_COMPLETE in ap-south-1. The pricing API returned USD 0.0112 per hour for the Linux t3.micro compute component. The load balancer, public IPv4 addresses, WAF, EBS and monitoring add separate costs. The USD 5 budget is for the whole account. Do not assume the lab can run for the entire month within it.
