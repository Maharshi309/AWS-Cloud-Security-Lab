#!/bin/bash
set -euo pipefail
export AWS_DEFAULT_REGION=ap-south-1
outputs=$(aws cloudformation describe-stacks --stack-name csl-service --query 'Stacks[0].Outputs' --output json)
get_output() {
  python3 -c 'import json,sys; print(next(i["OutputValue"] for i in json.load(sys.stdin) if i["OutputKey"]==sys.argv[1]))' "$1" <<< "$outputs"
}
host=$(get_output Host)
instance=$(get_output Instance)
target=$(aws elbv2 describe-target-groups --names csl-tg --query 'TargetGroups[0].TargetGroupArn' --output text)
[[ "$target" == *:"$(get_output Group)" ]]
aws elbv2 describe-target-health --target-group-arn "$target" --query 'TargetHealthDescriptions[].TargetHealth.State'
ip=$(aws ec2 describe-instances --instance-ids "$instance" --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
date -u
curl --noproxy '*' --max-time 12 -sS -w 'ALB HTTP %{http_code}\n' "http://$host/"
curl --noproxy '*' --max-time 6 -s -o /dev/null -w 'Origin HTTP %{http_code}\n' "http://$ip/" || echo "Origin curl exit $?"
if [[ "${1:-}" == block ]]; then
  curl --noproxy '*' --max-time 12 -sS -o /dev/null -w 'WAF test HTTP %{http_code}\n' "http://$host/lab-block-test"
fi
