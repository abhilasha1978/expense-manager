#!/bin/bash

# Deploy to AWS Elastic Beanstalk

set -e

AWS_REGION="us-east-1"
APP_NAME="expense-manager"
ENV_NAME="expense-manager-env"
PLATFORM="Docker running on 64bit Amazon Linux 2023"

echo "🚀 Deploying to Elastic Beanstalk..."
echo ""

# Step 1: Create application if it doesn't exist
echo "📦 Step 1: Setting up Elastic Beanstalk application..."
if aws elasticbeanstalk describe-applications --application-names ${APP_NAME} --region ${AWS_REGION} 2>/dev/null | grep -q ${APP_NAME}; then
    echo "✓ Application already exists"
else
    aws elasticbeanstalk create-application \
        --application-name ${APP_NAME} \
        --description "Expense Manager Streamlit App" \
        --region ${AWS_REGION}
    echo "✓ Application created"
fi
echo ""

# Step 2: Create Dockerrun.aws.json for Beanstalk
echo "📝 Step 2: Creating Dockerrun.aws.json..."
cat > Dockerrun.aws.json <<EOF
{
  "AWSEBDockerrunVersion": "1",
  "Image": {
    "Name": "604397567981.dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest",
    "Update": "true"
  },
  "Ports": [
    {
      "ContainerPort": 8501,
      "HostPort": 80
    }
  ]
}
EOF
echo "✓ Dockerrun.aws.json created"
echo ""

# Step 3: Create deployment package
echo "📦 Step 3: Creating deployment package..."
zip -q deployment.zip Dockerrun.aws.json
echo "✓ Deployment package created"
echo ""

# Step 4: Upload to S3
echo "☁️  Step 4: Uploading to S3..."
BUCKET_NAME="${APP_NAME}-deployments-$(date +%s)"
VERSION_LABEL="v$(date +%Y%m%d-%H%M%S)"

# Create S3 bucket
aws s3 mb s3://${BUCKET_NAME} --region ${AWS_REGION} 2>/dev/null || echo "Bucket may already exist"

# Upload zip
aws s3 cp deployment.zip s3://${BUCKET_NAME}/${VERSION_LABEL}.zip --region ${AWS_REGION}
echo "✓ Uploaded to S3"
echo ""

# Step 5: Create application version
echo "🏷️  Step 5: Creating application version..."
aws elasticbeanstalk create-application-version \
    --application-name ${APP_NAME} \
    --version-label ${VERSION_LABEL} \
    --source-bundle S3Bucket=${BUCKET_NAME},S3Key=${VERSION_LABEL}.zip \
    --region ${AWS_REGION}
echo "✓ Application version created"
echo ""

# Step 6: Create environment
echo "🌍 Step 6: Creating environment..."
if aws elasticbeanstalk describe-environments --application-name ${APP_NAME} --environment-names ${ENV_NAME} --region ${AWS_REGION} 2>/dev/null | grep -q ${ENV_NAME}; then
    echo "Environment exists, updating..."
    aws elasticbeanstalk update-environment \
        --application-name ${APP_NAME} \
        --environment-name ${ENV_NAME} \
        --version-label ${VERSION_LABEL} \
        --region ${AWS_REGION}
else
    echo "Creating new environment..."
    aws elasticbeanstalk create-environment \
        --application-name ${APP_NAME} \
        --environment-name ${ENV_NAME} \
        --version-label ${VERSION_LABEL} \
        --solution-stack-name "64bit Amazon Linux 2023 v4.3.4 running Docker" \
        --option-settings Namespace=aws:autoscaling:launchconfiguration,OptionName=IamInstanceProfile,Value=aws-elasticbeanstalk-ec2-role \
        --region ${AWS_REGION}
fi
echo "✓ Environment created/updated"
echo ""

# Step 7: Wait and get URL
echo "⏳ Waiting for environment to be ready (this may take 5-10 minutes)..."
aws elasticbeanstalk wait environment-updated \
    --application-name ${APP_NAME} \
    --environment-names ${ENV_NAME} \
    --region ${AWS_REGION} 2>/dev/null || echo "Still deploying..."

sleep 30

ENV_URL=$(aws elasticbeanstalk describe-environments \
    --application-name ${APP_NAME} \
    --environment-names ${ENV_NAME} \
    --region ${AWS_REGION} \
    --query 'Environments[0].CNAME' \
    --output text)

echo ""
echo "✅ Deployment complete!"
echo ""
echo "🌍 Your app is available at: http://${ENV_URL}"
echo ""
echo "📊 To check status:"
echo "   aws elasticbeanstalk describe-environments --application-name ${APP_NAME} --environment-names ${ENV_NAME} --region ${AWS_REGION}"
echo ""
echo "🗑️  To terminate:"
echo "   aws elasticbeanstalk terminate-environment --environment-name ${ENV_NAME} --region ${AWS_REGION}"

# Cleanup
rm deployment.zip Dockerrun.aws.json
