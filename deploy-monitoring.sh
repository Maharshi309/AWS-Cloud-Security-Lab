#!/bin/bash
set -euo pipefail
export AWS_DEFAULT_REGION=ap-south-1
params=$(aws cloudformation describe-stacks --stack-name csl-service --query "Stacks[0].Outputs[?OutputKey!='Host'].{ParameterKey:OutputKey,ParameterValue:OutputValue}" --output json)
aws cloudformation create-stack --stack-name csl-monitoring --template-body file://monitoring.yaml --parameters "$params" --capabilities CAPABILITY_IAM --tags Key=Project,Value=CloudSecurityLab Key=Environment,Value=Lab --on-failure ROLLBACK --query 'StackId!=`null`'
