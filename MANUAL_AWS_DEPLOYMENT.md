# Manual AWS Deployment Guide

Since your IAM user lacks CLI permissions, follow these steps in the AWS Console:

## Prerequisites
- Docker installed locally
- AWS Console access with appropriate permissions

## Step 1: Create ECR Repository

1. Go to AWS Console → ECR (Elastic Container Registry)
2. Click "Create repository"
3. Repository name: `expense-manager`
4. Leave other settings as default
5. Click "Create repository"

## Step 2: Build and Push Docker Image

1. In your terminal, get ECR login command:
```bash
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 604397567981.dkr.ecr.us-east-1.amazonaws.com
```

2. Build the Docker image:
```bash
docker build -t expense-manager .
```

3. Tag the image:
```bash
docker tag expense-manager:latest 604397567981.dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest
```

4. Push to ECR:
```bash
docker push 604397567981.dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest
```

## Step 3: Deploy with App Runner

1. Go to AWS Console → App Runner
2. Click "Create service"
3. Source: "Container registry" → "Amazon ECR"
4. Browse and select your `expense-manager` repository
5. Image tag: `latest`
6. Deployment trigger: "Manual"
7. Click "Next"
8. Service name: `expense-manager`
9. Port: `8501`
10. CPU: 1 vCPU
11. Memory: 2 GB
12. Click "Next" → "Next" → "Create & deploy"

## Step 4: Access Your App

1. Wait 5-10 minutes for deployment
2. Copy the service URL from App Runner dashboard
3. Open in browser: `https://[your-service-url]`

## Alternative: Deploy to Elastic Beanstalk

If App Runner doesn't work, try Elastic Beanstalk:

1. Go to AWS Console → Elastic Beanstalk
2. Click "Create application"
3. Application name: `expense-manager`
4. Platform: Docker
5. Upload your code (zip the project files)
6. Click "Create application"
7. Wait for deployment
8. Access via the provided URL

## Troubleshooting

If you get permission errors:
- Contact your AWS administrator
- Request these policies:
  - `AmazonEC2ContainerRegistryFullAccess`
  - `AWSAppRunnerFullAccess`
  - Or `AdministratorAccess-AWSElasticBeanstalk`
