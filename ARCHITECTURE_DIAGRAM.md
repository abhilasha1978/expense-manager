# Expense Manager - Visual Architecture Diagram

## High-Level Architecture

```mermaid
graph TB
    subgraph "Developer Environment"
        DEV[Developer]
        CODE[app.py + Dockerfile]
        LOCAL[Local Docker Build]
    end
    
    subgraph "AWS Cloud"
        subgraph "Container Registry"
            ECR[AWS ECR<br/>expense-manager repository]
        end
        
        subgraph "Identity & Access"
            IAM[AWS IAM<br/>AppRunnerECRAccessRole]
        end
        
        subgraph "Compute"
            APPRUNNER[AWS App Runner<br/>Service: expense-manager<br/>CPU: 1 vCPU<br/>Memory: 2 GB<br/>Port: 8501]
            CONTAINER[Running Container<br/>Streamlit App]
        end
        
        subgraph "Storage"
            JSON[expenses.json<br/>File Storage]
        end
    end
    
    USER[End Users<br/>Web Browser]
    
    DEV -->|1. Write Code| CODE
    CODE -->|2. Build Image| LOCAL
    LOCAL -->|3. Push Image| ECR
    ECR -->|4. Pull Image| APPRUNNER
    IAM -->|5. Authorize| APPRUNNER
    APPRUNNER -->|6. Run| CONTAINER
    CONTAINER -->|7. Read/Write| JSON
    USER -->|8. HTTPS Request| APPRUNNER
    APPRUNNER -->|9. Response| USER
    
    style ECR fill:#FF9900
    style IAM fill:#DD344C
    style APPRUNNER fill:#FF9900
    style CONTAINER fill:#146EB4
    style JSON fill:#3F8624
```

## Deployment Flow

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Docker as Docker CLI
    participant ECR as AWS ECR
    participant IAM as AWS IAM
    participant AppRunner as AWS App Runner
    participant User as End User
    
    Dev->>Docker: 1. Build Docker image
    Docker-->>Dev: Image built locally
    
    Dev->>ECR: 2. Create repository
    ECR-->>Dev: Repository created
    
    Dev->>ECR: 3. Push Docker image
    ECR-->>Dev: Image pushed successfully
    
    Dev->>IAM: 4. Create AppRunnerECRAccessRole
    IAM-->>Dev: Role created with ECR permissions
    
    Dev->>AppRunner: 5. Create service with ECR image
    AppRunner->>IAM: 6. Assume role
    IAM-->>AppRunner: Role assumed
    
    AppRunner->>ECR: 7. Pull image
    ECR-->>AppRunner: Image pulled
    
    AppRunner->>AppRunner: 8. Start container on port 8501
    AppRunner->>AppRunner: 9. Run health checks
    AppRunner-->>Dev: Service running at public URL
    
    User->>AppRunner: 10. Access application (HTTPS)
    AppRunner-->>User: Streamlit UI response
```

## Application Data Flow

```mermaid
flowchart LR
    subgraph "User Interface"
        BROWSER[Web Browser]
    end
    
    subgraph "AWS App Runner"
        LB[Load Balancer<br/>HTTPS]
        
        subgraph "Container"
            STREAMLIT[Streamlit App<br/>Port 8501]
            SESSION[Session State<br/>In-Memory]
            FILE[expenses.json<br/>Persistent Storage]
        end
    end
    
    BROWSER -->|1. Add/View Expense| LB
    LB -->|2. Forward Request| STREAMLIT
    STREAMLIT -->|3. Update State| SESSION
    SESSION -->|4. Save Data| FILE
    FILE -->|5. Load Data| SESSION
    SESSION -->|6. Render UI| STREAMLIT
    STREAMLIT -->|7. HTML Response| LB
    LB -->|8. HTTPS Response| BROWSER
    
    style LB fill:#FF9900
    style STREAMLIT fill:#FF4B4B
    style SESSION fill:#FFA500
    style FILE fill:#3F8624
```

## AWS Services Architecture

```mermaid
graph TB
    subgraph "AWS Account: 604397567981"
        subgraph "Region: us-east-1"
            subgraph "ECR - Container Registry"
                REPO[Repository: expense-manager<br/>URI: 604397567981.dkr.ecr.us-east-1<br/>.amazonaws.com/expense-manager]
                IMAGE[Docker Image<br/>Python 3.11 + Streamlit<br/>Size: ~500 MB]
            end
            
            subgraph "IAM - Identity & Access Management"
                ROLE[Role: AppRunnerECRAccessRole<br/>Trust: build.apprunner.amazonaws.com]
                POLICY[Policy: AWSAppRunnerServicePolicyForECRAccess]
            end
            
            subgraph "App Runner - Managed Container Service"
                SERVICE[Service: expense-manager<br/>URL: m69iy8pj8s.us-east-1.awsapprunner.com]
                CONFIG[Configuration:<br/>- Auto Scaling: Enabled<br/>- Health Check: TCP:8501<br/>- Public Access: Enabled]
                INSTANCE[Container Instance<br/>1 vCPU, 2 GB RAM]
            end
            
            subgraph "CloudWatch - Monitoring"
                METRICS[Metrics:<br/>- Request Count<br/>- Response Time<br/>- CPU/Memory Usage]
                LOGS[Logs:<br/>- Application Logs<br/>- System Logs<br/>- Deployment Logs]
            end
        end
    end
    
    INTERNET[Internet Users]
    
    REPO --> IMAGE
    ROLE --> POLICY
    SERVICE --> CONFIG
    SERVICE --> INSTANCE
    
    IMAGE -.->|Pull| INSTANCE
    ROLE -.->|Authorize| SERVICE
    INSTANCE -.->|Send Metrics| METRICS
    INSTANCE -.->|Send Logs| LOGS
    INTERNET -->|HTTPS| SERVICE
    
    style REPO fill:#FF9900
    style ROLE fill:#DD344C
    style SERVICE fill:#FF9900
    style INSTANCE fill:#146EB4
    style METRICS fill:#FF9900
    style LOGS fill:#FF9900
```

## Security Architecture

```mermaid
graph TB
    subgraph "Security Layers"
        subgraph "Network Security"
            HTTPS[HTTPS Only<br/>TLS 1.2+]
            PUBLIC[Public Access<br/>Controlled by App Runner]
        end
        
        subgraph "IAM Security"
            LEAST[Least Privilege Access]
            RBAC[Role-Based Access Control]
            S2S[Service-to-Service Auth]
        end
        
        subgraph "Container Security"
            SCAN[Image Scanning<br/>Enabled in ECR]
            IMMUTABLE[Immutable Image Tags]
            NOROOT[Non-Root User]
        end
        
        subgraph "Application Security"
            NOAUTH[No Authentication<br/>Add if needed]
            EPHEMERAL[Ephemeral Data Storage]
            SESSION_SEC[Session-Based State]
        end
    end
    
    USER[End User] -->|Protected by| HTTPS
    HTTPS --> PUBLIC
    PUBLIC --> LEAST
    LEAST --> RBAC
    RBAC --> S2S
    S2S --> SCAN
    SCAN --> IMMUTABLE
    IMMUTABLE --> NOROOT
    NOROOT --> NOAUTH
    NOAUTH --> EPHEMERAL
    EPHEMERAL --> SESSION_SEC
    
    style HTTPS fill:#00AA00
    style LEAST fill:#00AA00
    style SCAN fill:#00AA00
    style NOAUTH fill:#FFA500
```

## Cost Breakdown

```mermaid
pie title Monthly AWS Cost Estimate
    "App Runner (Compute)" : 85
    "ECR (Storage)" : 5
    "Data Transfer" : 5
    "CloudWatch (Monitoring)" : 5
```

## Component Interaction Timeline

```mermaid
gantt
    title Deployment & Runtime Timeline
    dateFormat YYYY-MM-DD
    section Development
    Write Code           :done, dev1, 2024-01-01, 1d
    Build Docker Image   :done, dev2, after dev1, 1d
    section AWS Setup
    Create ECR Repo      :done, aws1, after dev2, 1h
    Push Image to ECR    :done, aws2, after aws1, 1h
    Create IAM Role      :done, aws3, after aws2, 1h
    section Deployment
    Create App Runner    :done, deploy1, after aws3, 2h
    Health Checks        :done, deploy2, after deploy1, 5m
    Service Running      :active, runtime, after deploy2, 30d
```

## Request Flow Detail

```mermaid
sequenceDiagram
    participant User
    participant Browser
    participant AppRunner
    participant Container
    participant Streamlit
    participant Storage
    
    User->>Browser: 1. Open expense manager URL
    Browser->>AppRunner: 2. HTTPS GET request
    AppRunner->>Container: 3. Route to container port 8501
    Container->>Streamlit: 4. Handle request
    Streamlit->>Storage: 5. Load expenses.json
    Storage-->>Streamlit: 6. Return expense data
    Streamlit->>Streamlit: 7. Render UI with data
    Streamlit-->>Container: 8. HTML response
    Container-->>AppRunner: 9. Return response
    AppRunner-->>Browser: 10. HTTPS response
    Browser-->>User: 11. Display expense manager UI
    
    User->>Browser: 12. Add new expense
    Browser->>AppRunner: 13. HTTPS POST request
    AppRunner->>Container: 14. Route to container
    Container->>Streamlit: 15. Process form data
    Streamlit->>Storage: 16. Update expenses.json
    Storage-->>Streamlit: 17. Confirm save
    Streamlit->>Streamlit: 18. Update session state
    Streamlit-->>Container: 19. Refresh UI
    Container-->>AppRunner: 20. Return response
    AppRunner-->>Browser: 21. HTTPS response
    Browser-->>User: 22. Show updated expenses
```

