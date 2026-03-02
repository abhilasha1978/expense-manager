#!/bin/bash

# This script must be run by an AWS admin to create the App Runner IAM role

set -e

ROLE_NAME="AppRunnerECRAccessRole"
AWS_ACCOUNT_ID="604397567981"

echo "🔐 Creating IAM role for App Runner..."

# Create trust policy
cat > /tmp/trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "build.apprunner.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

# Create role
aws iam create-role \
    --role-name ${ROLE_NAME} \
    --assume-role-policy-document file:///tmp/trust-policy.json

# Attach policy
aws iam attach-role-policy \
    --role-name ${ROLE_NAME} \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSAppRunnerServicePolicyForECRAccess

rm /tmp/trust-policy.json

echo "✅ Role created: arn:aws:iam::${AWS_ACCOUNT_ID}:role/${ROLE_NAME}"
echo ""
echo "Now you can run: ./deploy-to-aws.sh"
