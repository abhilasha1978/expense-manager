#!/bin/bash

# Simple deployment script for Expense Manager

echo "╔════════════════════════════════════════════════════════════╗"
echo "║   🚀 EXPENSE MANAGER - DEPLOYMENT HELPER                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Check if git is configured
if ! git config user.name > /dev/null 2>&1; then
    echo "⚠️  Git is not configured. Let's set it up!"
    echo ""
    read -p "Enter your name: " GIT_NAME
    read -p "Enter your email: " GIT_EMAIL
    
    git config --global user.name "$GIT_NAME"
    git config --global user.email "$GIT_EMAIL"
    echo "✅ Git configured!"
    echo ""
fi

# Get GitHub username
echo "📝 GitHub Setup"
echo "──────────────────────────────────────────────────────────"
read -p "Enter your GitHub username: " GITHUB_USERNAME

if [ -z "$GITHUB_USERNAME" ]; then
    echo "❌ GitHub username is required!"
    exit 1
fi

echo ""
echo "📋 STEP 1: Create GitHub Repository"
echo "──────────────────────────────────────────────────────────"
echo "1. Open this link: https://github.com/new"
echo "2. Repository name: expense-manager"
echo "3. Select: PUBLIC ✅"
echo "4. Click: Create repository"
echo ""
read -p "Press ENTER when you've created the repository..."

echo ""
echo "📤 STEP 2: Pushing code to GitHub..."
echo "──────────────────────────────────────────────────────────"

# Remove existing remote if it exists
git remote remove origin 2>/dev/null

# Add new remote
git remote add origin "https://github.com/$GITHUB_USERNAME/expense-manager.git"

# Add all files
git add .

# Commit
git commit -m "Deploy expense manager to Streamlit Cloud" 2>/dev/null || echo "Using existing commit"

# Push
echo ""
echo "Pushing to GitHub..."
echo "⚠️  If prompted for password, use a Personal Access Token"
echo "   Get one at: https://github.com/settings/tokens"
echo ""

if git push -u origin main; then
    echo ""
    echo "✅ Successfully pushed to GitHub!"
    echo ""
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║   🎉 CODE IS ON GITHUB!                                    ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "📋 STEP 3: Deploy to Streamlit Cloud"
    echo "──────────────────────────────────────────────────────────"
    echo "1. Open: https://share.streamlit.io"
    echo "2. Click: 'New app'"
    echo "3. Repository: $GITHUB_USERNAME/expense-manager"
    echo "4. Branch: main"
    echo "5. Main file: app.py"
    echo "6. Click: Deploy!"
    echo ""
    echo "🌐 Your app will be live at:"
    echo "   https://$GITHUB_USERNAME-expense-manager.streamlit.app"
    echo ""
    echo "⏱️  Deployment takes 2-3 minutes"
    echo ""
else
    echo ""
    echo "❌ Push failed!"
    echo ""
    echo "Common solutions:"
    echo "1. Use Personal Access Token as password"
    echo "   Get one: https://github.com/settings/tokens"
    echo ""
    echo "2. Or try SSH:"
    echo "   git remote set-url origin git@github.com:$GITHUB_USERNAME/expense-manager.git"
    echo "   git push -u origin main"
    echo ""
fi
