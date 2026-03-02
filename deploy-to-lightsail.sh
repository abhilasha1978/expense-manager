#!/bin/bash

# Deploy Expense Manager to AWS Lightsail Container Service
# Lightsail is simpler and more reliable for Streamlit apps

set -e

SERVICE_NAME="expense-manager"
REGION="us-east-1"
ECR_IMAGE="604397567981.dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest"

echo "🚀 Deploying to AWS Lightsail Container Service..."
echo ""

# Step 1: Create container service (if it doesn't exist)
echo "📦 Step 1: Creating Lightsail container service..."
if aws lightsail get-container-services --service-name "$SERVICE_NAME" --region "$REGION" 2>/dev/null; then
    echo "✓ Service already exists"
else
    echo "Creating new container service..."
    aws lightsail create-container-service \
        --service-name "$SERVICE_NAME" \
        --power small \
        --scale 1 \
        --region "$REGION"
    
    echo "⏳ Waiting for service to be ready (this takes 2-3 minutes)..."
    sleep 120
    echo "✓ Service created"
fi
echo ""

# Step 2: Push image to Lightsail
echo "📤 Step 2: Pushing image to Lightsail..."
aws lightsail push-container-image \
    --service-name "$SERVICE_NAME" \
    --label expense-manager \
    --image "$ECR_IMAGE" \
    --region "$REGION"
echo "✓ Image pushed"
echo ""

# Step 3: Get the image name from Lightsail
echo "🔍 Step 3: Getting Lightsail image name..."
IMAGE_NAME=$(aws lightsail get-container-images \
    --service-name "$SERVICE_NAME" \
    --region "$REGION" \
    --query "containerImages[0].image" \
    --output text)
echo "Image: $IMAGE_NAME"
echo ""

# Step 4: Create deployment
echo "🚀 Step 4: Creating deployment..."
cat > lightsail-deployment.json <<EOF
{
  "containers": {
    "expense-manager": {
      "image": "$IMAGE_NAME",
      "ports": {
        "8501": "HTTP"
      },
      "environment": {
        "STREAMLIT_SERVER_HEADLESS": "true",
        "STREAMLIT_SERVER_PORT": "8501",
        "STREAMLIT_SERVER_ADDRESS": "0.0.0.0"
      }
    }
  },
  "publicEndpoint": {
    "containerName": "expense-manager",
    "containerPort": 8501,
    "healthCheck": {
      "healthyThreshold": 2,
      "unhealthyThreshold": 10,
      "timeoutSeconds": 10,
      "intervalSeconds": 30,
      "path": "/",
      "successCodes": "200-499"
    }
  }
}
EOF

aws lightsail create-container-service-deployment \
    --service-name "$SERVICE_NAME" \
    --cli-input-json file://lightsail-deployment.json \
    --region "$REGION"

echo "✓ Deployment created"
echo ""

# Step 5: Wait and get URL
echo "⏳ Waiting for deployment to complete (2-3 minutes)..."
sleep 120

URL=$(aws lightsail get-container-services \
    --service-name "$SERVICE_NAME" \
    --region "$REGION" \
    --query "containerServices[0].url" \
    --output text)

echo ""
echo "✅ Deployment complete!"
echo ""
echo "🌐 Your app is available at: https://$URL"
echo ""
echo "📊 Check status:"
echo "   aws lightsail get-container-services --service-name $SERVICE_NAME --region $REGION"
echo ""
echo "🗑️  To delete:"
echo "   aws lightsail delete-container-service --service-name $SERVICE_NAME --region $REGION"
