# Expense Manager

A simple Streamlit web application for tracking personal expenses.

## Local Development

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Run the app:
```bash
streamlit run app.py
```

## AWS Deployment Options

### Option 1: AWS App Runner (Easiest)

1. Build and push Docker image to ECR:
```bash
aws ecr create-repository --repository-name expense-manager
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin [ACCOUNT_ID].dkr.ecr.us-east-1.amazonaws.com
docker build -t expense-manager .
docker tag expense-manager:latest [ACCOUNT_ID].dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest
docker push [ACCOUNT_ID].dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest
```

2. Create App Runner service via AWS Console or CLI

### Option 2: AWS EC2

1. Launch an EC2 instance (t2.micro for free tier)
2. SSH into instance and install Docker
3. Pull and run the container:
```bash
docker pull [ACCOUNT_ID].dkr.ecr.us-east-1.amazonaws.com/expense-manager:latest
docker run -p 80:8501 expense-manager
```

### Option 3: AWS ECS with Fargate

1. Create ECS cluster
2. Create task definition using the Docker image
3. Create service with load balancer

## Features

- Add expenses with amount, category, date, and description
- View total expenses and statistics
- Category-based expense breakdown
- Persistent storage using JSON file
