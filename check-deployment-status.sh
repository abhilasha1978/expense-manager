#!/bin/bash

# Script to check App Runner deployment status

SERVICE_ARN="arn:aws:apprunner:us-east-1:604397567981:service/expense-manager/6e6f0caa3fe14ee68e1ce47fd6f71b47"
REGION="us-east-1"

echo "🔍 Checking App Runner deployment status..."
echo ""

# Get service status
STATUS=$(aws apprunner describe-service \
  --service-arn "$SERVICE_ARN" \
  --region "$REGION" \
  --query "Service.Status" \
  --output text 2>&1)

URL=$(aws apprunner describe-service \
  --service-arn "$SERVICE_ARN" \
  --region "$REGION" \
  --query "Service.ServiceUrl" \
  --output text 2>&1)

echo "Service Status: $STATUS"
echo "Service URL: https://$URL"
echo ""

if [ "$STATUS" = "RUNNING" ]; then
  echo "✅ Your application is LIVE!"
  echo ""
  echo "🌐 Access your app at: https://$URL"
  echo ""
  echo "📊 View logs:"
  echo "   aws apprunner list-operations --service-arn $SERVICE_ARN --region $REGION"
elif [ "$STATUS" = "OPERATION_IN_PROGRESS" ]; then
  echo "⏳ Deployment in progress..."
  echo "   This usually takes 3-5 minutes"
  echo ""
  echo "Run this script again in a minute to check status"
elif [ "$STATUS" = "CREATE_FAILED" ] || [ "$STATUS" = "OPERATION_FAILED" ]; then
  echo "❌ Deployment failed"
  echo ""
  echo "Check operation logs:"
  aws apprunner list-operations \
    --service-arn "$SERVICE_ARN" \
    --region "$REGION" \
    --query "OperationSummaryList[0]" \
    --output json
else
  echo "Status: $STATUS"
fi
