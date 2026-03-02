#!/bin/bash

# Alternative deployment script using EC2 (if App Runner doesn't work)
# This creates a simple EC2 instance and runs the app with Docker

set -e

AWS_REGION="us-east-1"
INSTANCE_TYPE="t2.micro"
KEY_NAME="expense-manager-key"
SECURITY_GROUP_NAME="expense-manager-sg"

echo "🚀 Deploying to EC2..."
echo ""

# Step 1: Create key pair if it doesn't exist
echo "🔑 Step 1: Setting up SSH key pair..."
if aws ec2 describe-key-pairs --key-names ${KEY_NAME} --region ${AWS_REGION} 2>/dev/null; then
    echo "✓ Key pair already exists"
else
    aws ec2 create-key-pair \
        --key-name ${KEY_NAME} \
        --region ${AWS_REGION} \
        --query 'KeyMaterial' \
        --output text > ${KEY_NAME}.pem
    chmod 400 ${KEY_NAME}.pem
    echo "✓ Key pair created and saved to ${KEY_NAME}.pem"
fi
echo ""

# Step 2: Create security group
echo "🔒 Step 2: Setting up security group..."
VPC_ID=$(aws ec2 describe-vpcs --region ${AWS_REGION} --filters "Name=isDefault,Values=true" --query 'Vpcs[0].VpcId' --output text)

if aws ec2 describe-security-groups --group-names ${SECURITY_GROUP_NAME} --region ${AWS_REGION} 2>/dev/null; then
    echo "✓ Security group already exists"
    SG_ID=$(aws ec2 describe-security-groups --group-names ${SECURITY_GROUP_NAME} --region ${AWS_REGION} --query 'SecurityGroups[0].GroupId' --output text)
else
    SG_ID=$(aws ec2 create-security-group \
        --group-name ${SECURITY_GROUP_NAME} \
        --description "Security group for Expense Manager" \
        --vpc-id ${VPC_ID} \
        --region ${AWS_REGION} \
        --query 'GroupId' \
        --output text)
    
    # Allow HTTP traffic
    aws ec2 authorize-security-group-ingress \
        --group-id ${SG_ID} \
        --protocol tcp \
        --port 80 \
        --cidr 0.0.0.0/0 \
        --region ${AWS_REGION}
    
    # Allow SSH traffic
    aws ec2 authorize-security-group-ingress \
        --group-id ${SG_ID} \
        --protocol tcp \
        --port 22 \
        --cidr 0.0.0.0/0 \
        --region ${AWS_REGION}
    
    echo "✓ Security group created: ${SG_ID}"
fi
echo ""

# Step 3: Get latest Amazon Linux 2 AMI
echo "🖼️  Step 3: Finding latest AMI..."
AMI_ID=$(aws ec2 describe-images \
    --owners amazon \
    --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" \
    --query 'sort_by(Images, &CreationDate)[-1].ImageId' \
    --output text \
    --region ${AWS_REGION})
echo "✓ Using AMI: ${AMI_ID}"
echo ""

# Step 4: Create user data script
cat > /tmp/user-data.sh <<'EOF'
#!/bin/bash
yum update -y
yum install -y docker
service docker start
usermod -a -G docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Create app directory
mkdir -p /home/ec2-user/app
cd /home/ec2-user/app

# Create Dockerfile
cat > Dockerfile <<'DOCKERFILE'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
EXPOSE 8501
CMD ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0"]
DOCKERFILE

# Create requirements.txt
cat > requirements.txt <<'REQUIREMENTS'
streamlit==1.31.0
pandas==2.2.0
REQUIREMENTS

# Create app.py (copy your app code here)
cat > app.py <<'APPCODE'
import streamlit as st
import pandas as pd
from datetime import datetime
import json
import os

DATA_FILE = "expenses.json"

def load_expenses():
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, 'r') as f:
            return json.load(f)
    return []

def save_expenses(expenses):
    with open(DATA_FILE, 'w') as f:
        json.dump(expenses, f)

st.set_page_config(page_title="Expense Manager", page_icon="💰")
st.title("💰 Expense Manager")

if 'expenses' not in st.session_state:
    st.session_state.expenses = load_expenses()

st.header("Add New Expense")
col1, col2, col3 = st.columns(3)

with col1:
    amount = st.number_input("Amount ($)", min_value=0.01, step=0.01)
with col2:
    category = st.selectbox("Category", ["Food", "Transport", "Shopping", "Bills", "Entertainment", "Other"])
with col3:
    date = st.date_input("Date", datetime.now())

description = st.text_input("Description")

if st.button("Add Expense"):
    expense = {
        "amount": amount,
        "category": category,
        "date": str(date),
        "description": description
    }
    st.session_state.expenses.append(expense)
    save_expenses(st.session_state.expenses)
    st.success("Expense added!")
    st.rerun()

st.header("Expense Summary")

if st.session_state.expenses:
    df = pd.DataFrame(st.session_state.expenses)
    
    col1, col2, col3 = st.columns(3)
    with col1:
        st.metric("Total Expenses", f"${df['amount'].sum():.2f}")
    with col2:
        st.metric("Number of Expenses", len(df))
    with col3:
        st.metric("Average Expense", f"${df['amount'].mean():.2f}")
    
    st.subheader("By Category")
    category_summary = df.groupby('category')['amount'].sum().sort_values(ascending=False)
    st.bar_chart(category_summary)
    
    st.subheader("All Expenses")
    st.dataframe(df[['date', 'category', 'amount', 'description']].sort_values('date', ascending=False))
    
    if st.button("Clear All Expenses", type="secondary"):
        st.session_state.expenses = []
        save_expenses([])
        st.rerun()
else:
    st.info("No expenses recorded yet. Add your first expense above!")
APPCODE

# Build and run
docker build -t expense-manager .
docker run -d -p 80:8501 --restart always expense-manager

chown -R ec2-user:ec2-user /home/ec2-user/app
EOF

# Step 5: Launch EC2 instance
echo "🚀 Step 5: Launching EC2 instance..."
INSTANCE_ID=$(aws ec2 run-instances \
    --image-id ${AMI_ID} \
    --instance-type ${INSTANCE_TYPE} \
    --key-name ${KEY_NAME} \
    --security-group-ids ${SG_ID} \
    --user-data file:///tmp/user-data.sh \
    --region ${AWS_REGION} \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=expense-manager}]" \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "✓ Instance launched: ${INSTANCE_ID}"
echo ""

# Step 6: Wait for instance to be running
echo "⏳ Waiting for instance to be running..."
aws ec2 wait instance-running --instance-ids ${INSTANCE_ID} --region ${AWS_REGION}
echo "✓ Instance is running"
echo ""

# Step 7: Get public IP
PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids ${INSTANCE_ID} \
    --region ${AWS_REGION} \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)

echo ""
echo "✅ Deployment complete!"
echo ""
echo "🌍 Your app will be available at: http://${PUBLIC_IP}"
echo "   (Wait 2-3 minutes for Docker to build and start)"
echo ""
echo "🔑 SSH access:"
echo "   ssh -i ${KEY_NAME}.pem ec2-user@${PUBLIC_IP}"
echo ""
echo "📊 Instance ID: ${INSTANCE_ID}"
echo ""
echo "🗑️  To terminate the instance:"
echo "   aws ec2 terminate-instances --instance-ids ${INSTANCE_ID} --region ${AWS_REGION}"

# Clean up
rm /tmp/user-data.sh
