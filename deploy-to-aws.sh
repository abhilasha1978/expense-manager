#!/bin/bash

# AWS Deployment Script for Expense Manager
# This script deploys the Streamlit app to AWS App Runner

set -e

# Configuration
AWS_REGION="us-east-1"
AWS_ACCOUNT_ID="604397567981"
REPOSITORY_NAME="expense-manager"
APP_NAME="expense-manager"
ECR_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${REPOSITORY_NAME}"

echo "🚀 Starting AWS deployment for Expense Manager..."
echo "Region: ${AWS_REGION}"
echo "Account: ${AWS_ACCOUNT_ID}"
echo ""

# Step 1: Create ECR repository if it doesn't exist
echo "📦 Step 1: Setting up ECR repository..."
if aws ecr describe-repositories --repository-names ${REPOSITORY_NAME} --region ${AWS_REGION} 2>/dev/null; then
    echo "✓ ECR repository already exists"
else
    echo "Creating ECR repository..."
    aws ecr create-repository \
        --repository-name ${REPOSITORY_NAME} \
        --region ${AWS_REGION} \
        --image-scanning-configuration scanOnPush=true
    echo "✓ ECR repository created"
fi
echo ""

# Step 2: Login to ECR
echo "🔐 Step 2: Logging into ECR..."
aws ecr get-login-password --region ${AWS_REGION} | \
    docker login --username AWS --password-stdin ${ECR_URI}
echo "✓ Logged into ECR"
echo ""

# Step 3: Build Docker image
echo "🏗️  Step 3: Building Docker image..."
docker build -t ${REPOSITORY_NAME}:latest .
echo "✓ Docker image built"
echo ""

# Step 4: Tag and push to ECR
echo "📤 Step 4: Pushing image to ECR..."
docker tag ${REPOSITORY_NAME}:latest ${ECR_URI}:latest
docker push ${ECR_URI}:latest
echo "✓ Image pushed to ECR"
echo ""

# Step 5: Create App Runner service
echo "🌐 Step 5: Creating App Runner service..."

# Check if service already exists
if aws apprunner list-services --region ${AWS_REGION} --query "ServiceSummaryList[?ServiceName=='${APP_NAME}'].ServiceArn" --output text | grep -q .; then
    echo "Service already exists. Updating..."
    SERVICE_ARN=$(aws apprunner list-services --region ${AWS_REGION} --query "ServiceSummaryList[?ServiceName=='${APP_NAME}'].ServiceArn" --output text)
    
    aws apprunner update-service \
        --service-arn ${SERVICE_ARN} \
        --source-configuration "ImageRepository={ImageIdentifier=${ECR_URI}:latest,ImageRepositoryType=ECR,ImageConfiguration={Port=8501}}" \
        --region ${AWS_REGION}
    
    echo "✓ Service updated"
else
    echo "Creating new App Runner service..."
    echo "Note: This will create the IAM role automatically via App Runner"
    
    # Create service - App Runner will create the role automatically
    aws apprunner create-service \
        --service-name ${APP_NAME} \
        --source-configuration "ImageRepository={ImageIdentifier=${ECR_URI}:latest,ImageRepositoryType=ECR,ImageConfiguration={Port=8501}},AutoDeploymentsEnabled=true,AuthenticationConfiguration={ConnectionArn=}" \
        --instance-configuration "Cpu=1024,Memory=2048" \
        --region ${AWS_REGION} 2>&1 || {
            echo ""
            echo "⚠️  App Runner needs an IAM role. Creating via console method..."
            echo ""
            echo "Please create the IAM role manually:"
            echo "1. Go to IAM Console → Roles → Create Role"
            echo "2. Select 'AWS Service' → 'App Runner'"
            echo "3. Role name: AppRunnerECRAccessRole"
            echo "4. Attach policy: AWSAppRunnerServicePolicyForECRAccess"
            echo ""
            echo "Then run this command:"
            echo "aws apprunner create-service --service-name ${APP_NAME} --source-configuration 'ImageRepository={ImageIdentifier=${ECR_URI}:latest,ImageRepositoryType=ECR,ImageConfiguration={Port=8501}},AutoDeploymentsEnabled=true,AuthenticationConfiguration={AccessRoleArn=arn:aws:iam::${AWS_ACCOUNT_ID}:role/AppRunnerECRAccessRole}' --instance-configuration 'Cpu=1024,Memory=2048' --region ${AWS_REGION}"
            exit 1
        }
    
    echo "✓ Service created"
fi
echo ""

# Step 6: Get service URL
echo "⏳ Waiting for service to be ready..."
sleep 10

SERVICE_ARN=$(aws apprunner list-services --region ${AWS_REGION} --query "ServiceSummaryList[?ServiceName=='${APP_NAME}'].ServiceArn" --output text)
SERVICE_URL=$(aws apprunner describe-service --service-arn ${SERVICE_ARN} --region ${AWS_REGION} --query "Service.ServiceUrl" --output text)

echo ""
echo "✅ Deployment complete!"
echo ""
echo "🌍 Your app is available at: https://${SERVICE_URL}"
echo ""
echo "📊 To check service status:"
echo "   aws apprunner describe-service --service-arn ${SERVICE_ARN} --region ${AWS_REGION}"
echo ""
echo "🗑️  To delete the service:"
echo "   aws apprunner delete-service --service-arn ${SERVICE_ARN} --region ${AWS_REGION}"
