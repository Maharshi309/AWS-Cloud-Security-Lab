#!/bin/bash
set -euo pipefail
export AWS_DEFAULT_REGION=ap-south-1
params=$(aws cloudformation describe-stacks --stack-name csl-network --query 'Stacks[0].Outputs[].{ParameterKey:OutputKey,ParameterValue:OutputValue}' --output json)
aws cloudformation create-stack --stack-name csl-service --template-body file://service.yaml --parameters "$params" --capabilities CAPABILITY_NAMED_IAM --tags Key=Project,Value=CloudSecurityLab Key=Environment,Value=Lab --on-failure ROLLBACK --query 'StackId!=`null`'
