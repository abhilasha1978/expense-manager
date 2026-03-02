#!/bin/bash

# Script to set up required AWS IAM permissions
# Run this with an admin account to grant permissions to your IAM user

set -e

IAM_USER="AmazonQ"
AWS_ACCOUNT_ID="604397567981"

echo "🔐 Setting up AWS permissions for user: ${IAM_USER}"
echo ""

# Create policy document
cat > /tmp/expense-manager-policy.json <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ecr:GetAuthorizationToken",
                "ecr:BatchCheckLayerAvailability",
                "ecr:GetDownloadUrlForLayer",
                "ecr:BatchGetImage",
                "ecr:PutImage",
                "ecr:InitiateLayerUpload",
                "ecr:UploadLayerPart",
                "ecr:CompleteLayerUpload",
                "ecr:CreateRepository",
                "ecr:DescribeRepositories",
                "ecr:ListImages"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "apprunner:CreateService",
                "apprunner:UpdateService",
                "apprunner:DeleteService",
                "apprunner:DescribeService",
                "apprunner:ListServices",
                "apprunner:TagResource"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "iam:CreateServiceLinkedRole",
                "iam:PassRole"
            ],
            "Resource": "*",
            "Condition": {
                "StringLike": {
                    "iam:AWSServiceName": "apprunner.amazonaws.com"
                }
            }
        }
    ]
}
EOF

echo "📝 Creating IAM policy..."
POLICY_ARN=$(aws iam create-policy \
    --policy-name ExpenseManagerDeploymentPolicy \
    --policy-document file:///tmp/expense-manager-policy.json \
    --query 'Policy.Arn' \
    --output text 2>/dev/null || \
    echo "arn:aws:iam::${AWS_ACCOUNT_ID}:policy/ExpenseManagerDeploymentPolicy")

echo "✓ Policy ARN: ${POLICY_ARN}"
echo ""

echo "🔗 Attaching policy to user..."
aws iam attach-user-policy \
    --user-name ${IAM_USER} \
    --policy-arn ${POLICY_ARN}

echo "✓ Policy attached successfully"
echo ""

# Clean up
rm /tmp/expense-manager-policy.json

echo "✅ Permissions setup complete!"
echo ""
echo "The user '${IAM_USER}' now has permissions to:"
echo "  - Create and manage ECR repositories"
echo "  - Push Docker images to ECR"
echo "  - Create and manage App Runner services"
echo ""
echo "You can now run: ./deploy-to-aws.sh"
