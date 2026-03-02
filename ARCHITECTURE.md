# Expense Manager - Architecture & Flow

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER / DEVELOPER                             │
│                    (IAM User: AmazonQ)                              │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             │ AWS CLI / Console
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│   AWS IAM    │    │   AWS ECR    │    │ AWS App      │
│              │    │  (Container  │    │  Runner      │
│  - Roles     │    │  Registry)   │    │              │
│  - Policies  │    │              │    │  - Service   │
└──────────────┘    └──────────────┘    └──────────────┘
       │                    │                    │
       │                    │                    │
       │                    │                    │
       └────────────────────┴────────────────────┘
                             │
                             ▼
                    ┌──────────────┐
                    │   Internet   │
                    │    Users     │
                    └──────────────┘
```

## Detailed Component Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                    DEVELOPMENT ENVIRONMENT                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────┐     │
│  │   app.py     │      │ Dockerfile   │      │requirements  │     │
│  │              │      │              │      │    .txt      │     │
│  │ Streamlit    │─────▶│ Python 3.11  │─────▶│              │     │
│  │ Application  │      │ Base Image   │      │ streamlit    │     │
│  │              │      │              │      │ pandas       │     │
│  └──────────────┘      └──────────────┘      └──────────────┘     │
│         │                      │                                    │
│         │                      │                                    │
│         ▼                      ▼                                    │
│  ┌──────────────────────────────────────┐                          │
│  │      Docker Build Process            │                          │
│  │  docker build -t expense-manager .   │                          │
│  └──────────────────────────────────────┘                          │
│                        │                                            │
└────────────────────────┼────────────────────────────────────────────┘
                         │
                         │ docker push
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      AWS CLOUD SERVICES                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌────────────────────────────────────────────────────────────┐    │
│  │              AWS ECR (Elastic Container Registry)          │    │
│  │                                                             │    │
│  │  Repository: expense-manager                               │    │
│  │  URI: 604397567981.dkr.ecr.us-east-1.amazonaws.com/       │    │
│  │       expense-manager:latest                               │    │
│  │                                                             │    │
│  │  ┌─────────────────────────────────────────────┐          │    │
│  │  │  Docker Image (Streamlit App)               │          │    │
│  │  │  - Python 3.11                              │          │    │
│  │  │  - Streamlit + Pandas                       │          │    │
│  │  │  - Exposed Port: 8501                       │          │    │
│  │  └─────────────────────────────────────────────┘          │    │
│  └────────────────────────────────┬───────────────────────────┘    │
│                                   │                                 │
│                                   │ pulls image                     │
│                                   ▼                                 │
│  ┌────────────────────────────────────────────────────────────┐    │
│  │                    AWS IAM (Identity & Access)             │    │
│  │                                                             │    │
│  │  ┌──────────────────────────────────────────────────┐     │    │
│  │  │  Role: AppRunnerECRAccessRole                    │     │    │
│  │  │  Trust: build.apprunner.amazonaws.com            │     │    │
│  │  │  Policy: AWSAppRunnerServicePolicyForECRAccess   │     │    │
│  │  │  Allows: Pull images from ECR                    │     │    │
│  │  └──────────────────────────────────────────────────┘     │    │
│  │                          │                                  │    │
│  │                          │ assumes role                     │    │
│  └──────────────────────────┼──────────────────────────────────┘    │
│                             ▼                                       │
│  ┌────────────────────────────────────────────────────────────┐    │
│  │              AWS App Runner Service                        │    │
│  │                                                             │    │
│  │  Service Name: expense-manager                             │    │
│  │  Service URL: m69iy8pj8s.us-east-1.awsapprunner.com       │    │
│  │                                                             │    │
│  │  ┌─────────────────────────────────────────────┐          │    │
│  │  │  Configuration:                             │          │    │
│  │  │  - CPU: 1024 (1 vCPU)                       │          │    │
│  │  │  - Memory: 2048 MB (2 GB)                   │          │    │
│  │  │  - Port: 8501                                │          │    │
│  │  │  - Auto Scaling: Enabled                     │          │    │
│  │  │  - Health Check: TCP on port 8501           │          │    │
│  │  │    * Interval: 10s                           │          │    │
│  │  │    * Timeout: 5s                             │          │    │
│  │  │    * Healthy Threshold: 1                    │          │    │
│  │  │    * Unhealthy Threshold: 5                  │          │    │
│  │  └─────────────────────────────────────────────┘          │    │
│  │                          │                                  │    │
│  │                          │                                  │    │
│  │  ┌─────────────────────────────────────────────┐          │    │
│  │  │  Running Container Instance                 │          │    │
│  │  │  - Streamlit App on port 8501               │          │    │
│  │  │  - Persistent storage: expenses.json        │          │    │
│  │  │  - Public access enabled                     │          │    │
│  │  └─────────────────────────────────────────────┘          │    │
│  │                          │                                  │    │
│  └──────────────────────────┼──────────────────────────────────┘    │
│                             │                                       │
└─────────────────────────────┼───────────────────────────────────────┘
                              │
                              │ HTTPS
                              ▼
                    ┌──────────────────┐
                    │   End Users      │
                    │   (Web Browser)  │
                    │                  │
                    │  Access via:     │
                    │  https://        │
                    │  m69iy8pj8s...   │
                    └──────────────────┘
```

## IAM Permissions Required

### For IAM User: AmazonQ

```
┌─────────────────────────────────────────────────────────────┐
│                    IAM User Permissions                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  1. ECR Permissions (AmazonEC2ContainerRegistryFullAccess)  │
│     ✓ ecr:CreateRepository                                  │
│     ✓ ecr:GetAuthorizationToken                             │
│     ✓ ecr:BatchCheckLayerAvailability                       │
│     ✓ ecr:PutImage                                          │
│     ✓ ecr:InitiateLayerUpload                               │
│     ✓ ecr:UploadLayerPart                                   │
│     ✓ ecr:CompleteLayerUpload                               │
│     ✓ ecr:DescribeRepositories                              │
│                                                              │
│  2. App Runner Permissions (AWSAppRunnerFullAccess)         │
│     ✓ apprunner:CreateService                               │
│     ✓ apprunner:UpdateService                               │
│     ✓ apprunner:DeleteService                               │
│     ✓ apprunner:DescribeService                             │
│     ✓ apprunner:ListServices                                │
│     ✓ apprunner:ListOperations                              │
│                                                              │
│  3. IAM Permissions (IAMFullAccess or limited)              │
│     ✓ iam:CreateRole                                        │
│     ✓ iam:AttachRolePolicy                                  │
│     ✓ iam:GetRole                                           │
│     ✓ iam:PassRole                                          │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## Deployment Flow

```
Step 1: Local Development
┌─────────────────────────┐
│ Write app.py            │
│ Create Dockerfile       │
│ Define requirements.txt │
└───────────┬─────────────┘
            │
            ▼
Step 2: Build Docker Image
┌─────────────────────────┐
│ docker build -t         │
│ expense-manager .       │
└───────────┬─────────────┘
            │
            ▼
Step 3: Create ECR Repository
┌─────────────────────────┐
│ aws ecr create-         │
│ repository              │
└───────────┬─────────────┘
            │
            ▼
Step 4: Push to ECR
┌─────────────────────────┐
│ docker tag & push       │
│ to ECR                  │
└───────────┬─────────────┘
            │
            ▼
Step 5: Create IAM Role
┌─────────────────────────┐
│ Create                  │
│ AppRunnerECRAccessRole  │
└───────────┬─────────────┘
            │
            ▼
Step 6: Deploy to App Runner
┌─────────────────────────┐
│ aws apprunner           │
│ create-service          │
└───────────┬─────────────┘
            │
            ▼
Step 7: App Runner Provisions
┌─────────────────────────┐
│ - Pull image from ECR   │
│ - Start container       │
│ - Configure networking  │
│ - Run health checks     │
└───────────┬─────────────┘
            │
            ▼
Step 8: Service Running
┌─────────────────────────┐
│ App accessible at       │
│ public URL              │
└─────────────────────────┘
```

## Data Flow

```
┌──────────────┐
│   User       │
│   Browser    │
└──────┬───────┘
       │
       │ HTTPS Request
       │ (Add/View Expenses)
       ▼
┌──────────────────────┐
│  App Runner          │
│  Load Balancer       │
└──────┬───────────────┘
       │
       │ Forward to Container
       ▼
┌──────────────────────┐
│  Streamlit App       │
│  (Port 8501)         │
│                      │
│  ┌────────────────┐  │
│  │ Session State  │  │
│  │ (In Memory)    │  │
│  └────────────────┘  │
│         │            │
│         ▼            │
│  ┌────────────────┐  │
│  │ expenses.json  │  │
│  │ (File Storage) │  │
│  └────────────────┘  │
└──────┬───────────────┘
       │
       │ HTML Response
       ▼
┌──────────────┐
│   User       │
│   Browser    │
└──────────────┘
```

## Cost Breakdown (Estimated)

```
┌─────────────────────────────────────────────────────────┐
│                    AWS Service Costs                     │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  1. ECR (Elastic Container Registry)                    │
│     - Storage: $0.10/GB/month                           │
│     - Image size: ~500 MB                               │
│     - Cost: ~$0.05/month                                │
│                                                          │
│  2. App Runner                                          │
│     - Provisioned: $0.007/vCPU-hour + $0.0008/GB-hour   │
│     - 1 vCPU + 2 GB RAM                                 │
│     - Cost: ~$12-15/month (if running 24/7)             │
│     - Scales to 0 when idle (pay per use)               │
│                                                          │
│  3. Data Transfer                                       │
│     - First 100 GB/month: Free                          │
│     - Additional: $0.09/GB                              │
│                                                          │
│  Total Estimated Cost: $12-15/month                     │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

## Security Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Security Layers                       │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  1. Network Security                                    │
│     ✓ HTTPS only (TLS 1.2+)                             │
│     ✓ Public access controlled by App Runner            │
│     ✓ No direct container access                        │
│                                                          │
│  2. IAM Security                                        │
│     ✓ Least privilege access                            │
│     ✓ Role-based access control                         │
│     ✓ Service-to-service authentication                 │
│                                                          │
│  3. Container Security                                  │
│     ✓ Image scanning enabled in ECR                     │
│     ✓ Immutable image tags                              │
│     ✓ No root user in container                         │
│                                                          │
│  4. Application Security                                │
│     ✓ No authentication (add if needed)                 │
│     ✓ Data stored in container (ephemeral)              │
│     ✓ Session-based state management                    │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

## Monitoring & Logging

```
┌─────────────────────────────────────────────────────────┐
│              Available Monitoring Options                │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  1. App Runner Metrics (CloudWatch)                     │
│     - Request count                                     │
│     - Response time                                     │
│     - CPU/Memory utilization                            │
│     - Active instances                                  │
│                                                          │
│  2. App Runner Logs (CloudWatch Logs)                   │
│     - Application logs                                  │
│     - System logs                                       │
│     - Deployment logs                                   │
│                                                          │
│  3. Health Checks                                       │
│     - TCP health check on port 8501                     │
│     - Automatic restart on failure                      │
│                                                          │
└─────────────────────────────────────────────────────────┘
```
