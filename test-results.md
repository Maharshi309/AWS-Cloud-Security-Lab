# Acceptance results

| ID | Pass criterion | Result | UTC time | Evidence |
|---|---|---|---|---|
| T01 | Private routes local only | Pass | 2027-01-01 05:13 | [Routes](evidence.md#routing) |
| T02 | Direct instance HTTP denied while ALB works | Pass | 2027-01-01 05:19 | [HTTP](evidence.md#http-checks) |
| T03 | DescribeVpcs allowed and TerminateInstances implicitly denied | Pass | 2027-01-01 05:08 | [Simulation](evidence.md#policy-simulation) |
| T04 | Healthy target and HTTP 200 with Cloud Security Lab OK | Pass | 2027-01-01 05:21 | [HTTP](evidence.md#http-checks) |
| T05 | /lab-block-test returns HTTP 403 | Pass | 2027-01-01 05:19 | [HTTP](evidence.md#http-checks) |
| T06 | Block visible in logs and dashboard | Pass | 2027-01-01 05:20 | [Log and widget metric](evidence.md#monitoring) |
| T07 | Alarm transitions from OK to ALARM and email arrives | Fail (email unverified) | 2027-01-01 05:37 | [SNS action](evidence.md#monitoring) |
| T08 | No remaining billable lab resources | Pass | 2027-01-01 05:40 | [Cleanup](evidence.md#cleanup) |

The lab has been deleted. On a future deployment, run only against the authorized lab after confirming its current ALB DNS name and instance IP.

```bash
curl --max-time 10 -i "http://${ALB_DNS:?}/"
curl --max-time 10 -i "http://${INSTANCE_IP:?}/"
curl --max-time 10 -i "http://${ALB_DNS:?}/lab-block-test"
```

### T07 retest

At 05:35:44 UTC the WAF test returned 403 while csl-blocked was OK. CloudWatch entered ALARM at 05:36:42 UTC. SNS recorded one publication. Despite the reported confirmation, the topic showed zero confirmed and one pending subscription. No email delivery was verified. The alarm and publication passed, but the end-to-end test failed. For a future run, verify an active SNS subscription before triggering the test.
