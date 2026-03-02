# How to Add Permissions to AmazonQ User

## Option 1: AWS Console (Easiest - 5 minutes)

### Step 1: Login to AWS Console
1. Go to https://console.aws.amazon.com/
2. Login with an account that has Administrator access

### Step 2: Navigate to IAM
1. In the search bar at the top, type "IAM"
2. Click on "IAM" (Identity and Access Management)

### Step 3: Find the User
1. Click "Users" in the left sidebar
2. Search for and click on "AmazonQ"

### Step 4: Add Permissions
1. Click the "Add permissions" button
2. Select "Attach policies directly"
3. Search for and check these policies:
   - ✅ `AWSAppRunnerFullAccess`
   - ✅ `AmazonEC2ContainerRegistryFullAccess` (already has this)
   - ✅ `IAMFullAccess` (or at minimum `IAMReadOnlyAccess` + ability to create roles)

4. Click "Next"
5. Click "Add permissions"

### Step 5: Verify
Run this command to verify:
```bash
aws iam list-attached-user-policies --user-name AmazonQ
```

---

## Option 2: AWS CLI (For Admins)

Run these commands with an admin account:

```bash
# Add App Runner permissions
aws iam attach-user-policy \
    --user-name AmazonQ \
    --policy-arn arn:aws:iam::aws:policy/AWSAppRunnerFullAccess

# Add IAM permissions (for creating roles)
aws iam attach-user-policy \
    --user-name AmazonQ \
    --policy-arn arn:aws:iam::aws:policy/IAMFullAccess
```

---

## Option 3: Minimal Permissions (Most Secure)

If you want to grant only the minimum required permissions, create a custom policy:

### Step 1: Create Custom Policy
1. Go to IAM → Policies → Create policy
2. Click "JSON" tab
3. Paste this policy:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "apprunner:*",
                "ecr:*",
                "iam:CreateRole",
                "iam:AttachRolePolicy",
                "iam:GetRole",
                "iam:PassRole",
                "iam:CreateServiceLinkedRole"
            ],
            "Resource": "*"
        }
    ]
}
```

4. Click "Next"
5. Policy name: `ExpenseManagerDeploymentPolicy`
6. Click "Create policy"

### Step 2: Attach to User
1. Go to IAM → Users → AmazonQ
2. Click "Add permissions" → "Attach policies directly"
3. Search for `ExpenseManagerDeploymentPolicy`
4. Check the box and click "Add permissions"

---

## Alternative: Use EC2 Instead

If you prefer EC2 deployment, attach this policy instead:

```bash
aws iam attach-user-policy \
    --user-name AmazonQ \
    --policy-arn arn:aws:iam::aws:policy/AmazonEC2FullAccess
```

Or in the console:
1. IAM → Users → AmazonQ → Add permissions
2. Search for and attach: `AmazonEC2FullAccess`

---

## After Adding Permissions

Once permissions are added, run:

```bash
# For App Runner deployment (recommended)
./create-apprunner-role.sh
./deploy-to-aws.sh

# OR for EC2 deployment
./deploy-to-ec2.sh
```

---

## Verification Commands

Check what policies are currently attached:
```bash
aws iam list-attached-user-policies --user-name AmazonQ
```

Test specific permissions:
```bash
# Test App Runner
aws apprunner list-services --region us-east-1

# Test EC2
aws ec2 describe-regions --region us-east-1

# Test IAM
aws iam list-roles --max-items 1
```

---

## Quick Reference

**Current Status:**
- ✅ ECR access (can push Docker images)
- ❌ App Runner access (can't create services)
- ❌ EC2 access (can't create instances)
- ❌ IAM access (can't create roles)

**What's Needed:**
- Add `AWSAppRunnerFullAccess` + `IAMFullAccess`
- OR add `AmazonEC2FullAccess`

**Account Details:**
- AWS Account: 604397567981
- IAM User: AmazonQ
- Region: us-east-1
