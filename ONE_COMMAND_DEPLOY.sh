#!/bin/bash

# ONE COMMAND TO DEPLOY EVERYTHING
# Just run: ./ONE_COMMAND_DEPLOY.sh

clear
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║     🚀 EXPENSE MANAGER - ONE-COMMAND DEPLOYMENT 🚀          ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "This script will:"
echo "  ✓ Configure git"
echo "  ✓ Push to GitHub"
echo "  ✓ Give you deployment instructions"
echo ""
echo "Press Ctrl+C to cancel, or press ENTER to continue..."
read

# Step 1: Git Configuration
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  STEP 1: Git Configuration"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if ! git config user.name > /dev/null 2>&1; then
    read -p "Your name: " GIT_NAME
    read -p "Your email: " GIT_EMAIL
    git config --global user.name "$GIT_NAME"
    git config --global user.email "$GIT_EMAIL"
    echo "✅ Git configured"
else
    echo "✅ Git already configured as: $(git config user.name)"
fi

# Step 2: GitHub Username
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  STEP 2: GitHub Repository"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
read -p "Your GitHub username: " GITHUB_USERNAME

if [ -z "$GITHUB_USERNAME" ]; then
    echo "❌ GitHub username required!"
    exit 1
fi

echo ""
echo "⏸️  PAUSE: Create GitHub Repository"
echo "────────────────────────────────────────────────────────────"
echo "1. Open: https://github.com/new"
echo "2. Name: expense-manager"
echo "3. Select: PUBLIC ✅"
echo "4. Click: Create repository"
echo ""
read -p "Press ENTER when done..."

# Step 3: Push to GitHub
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  STEP 3: Pushing to GitHub"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

git remote remove origin 2>/dev/null
git remote add origin "https://github.com/$GITHUB_USERNAME/expense-manager.git"
git add .
git commit -m "Deploy expense manager" 2>/dev/null || echo "Using existing commit"

echo ""
echo "Pushing to GitHub..."
echo "💡 TIP: Use Personal Access Token as password"
echo "   Get one at: https://github.com/settings/tokens"
echo ""

if git push -u origin main 2>&1; then
    SUCCESS=true
else
    SUCCESS=false
fi

echo ""
if [ "$SUCCESS" = true ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  ✅ SUCCESS! CODE IS ON GITHUB!"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "🌐 Repository: https://github.com/$GITHUB_USERNAME/expense-manager"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  FINAL STEP: Deploy to Streamlit Cloud"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "1. Open: https://share.streamlit.io"
    echo "2. Sign in with GitHub"
    echo "3. Click: 'New app'"
    echo "4. Fill in:"
    echo "   • Repository: $GITHUB_USERNAME/expense-manager"
    echo "   • Branch: main"
    echo "   • Main file: app.py"
    echo "5. Click: 'Deploy!'"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  🎉 YOUR APP WILL BE LIVE AT:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "  https://$GITHUB_USERNAME-expense-manager.streamlit.app"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
else
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  ⚠️  PUSH FAILED - TRY THIS:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "1. Get Personal Access Token:"
    echo "   https://github.com/settings/tokens"
    echo ""
    echo "2. Generate new token (classic)"
    echo "3. Select 'repo' scope"
    echo "4. Copy the token"
    echo ""
    echo "5. Run this command:"
    echo "   git push -u origin main"
    echo ""
    echo "6. Use token as password when prompted"
    echo ""
fi
