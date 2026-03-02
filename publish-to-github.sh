#!/bin/bash

# Quick script to publish Expense Manager to GitHub

echo "🚀 Publishing Expense Manager to GitHub"
echo ""

# Check if git is initialized
if [ ! -d .git ]; then
    echo "Initializing git repository..."
    git init
    git branch -M main
fi

# Prompt for GitHub username
read -p "Enter your GitHub username: " GITHUB_USERNAME

if [ -z "$GITHUB_USERNAME" ]; then
    echo "❌ GitHub username is required"
    exit 1
fi

echo ""
echo "📝 Repository will be created at: https://github.com/$GITHUB_USERNAME/expense-manager"
echo ""
echo "⚠️  Make sure you've created the repository on GitHub first!"
echo "   Go to: https://github.com/new"
echo "   Repository name: expense-manager"
echo "   Make it PUBLIC (required for free Streamlit Cloud)"
echo ""
read -p "Have you created the repository? (y/n): " CONFIRM

if [ "$CONFIRM" != "y" ]; then
    echo "Please create the repository first, then run this script again"
    exit 0
fi

# Add remote if not exists
if ! git remote | grep -q origin; then
    echo "Adding GitHub remote..."
    git remote add origin "https://github.com/$GITHUB_USERNAME/expense-manager.git"
else
    echo "Updating GitHub remote..."
    git remote set-url origin "https://github.com/$GITHUB_USERNAME/expense-manager.git"
fi

# Add all files
echo "📦 Adding files..."
git add .

# Commit
echo "💾 Committing changes..."
git commit -m "Initial commit - Expense Manager Streamlit app" || echo "No changes to commit"

# Push
echo "📤 Pushing to GitHub..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Successfully pushed to GitHub!"
    echo ""
    echo "🌐 Your repository: https://github.com/$GITHUB_USERNAME/expense-manager"
    echo ""
    echo "🚀 Next steps:"
    echo "1. Go to https://share.streamlit.io"
    echo "2. Click 'New app'"
    echo "3. Select your repository: $GITHUB_USERNAME/expense-manager"
    echo "4. Main file: app.py"
    echo "5. Click 'Deploy!'"
    echo ""
    echo "Your app will be live at: https://$GITHUB_USERNAME-expense-manager.streamlit.app"
else
    echo ""
    echo "❌ Push failed. You may need to authenticate."
    echo ""
    echo "Options:"
    echo "1. Use Personal Access Token:"
    echo "   - Go to: https://github.com/settings/tokens"
    echo "   - Generate new token (classic) with 'repo' scope"
    echo "   - Use token as password when prompted"
    echo ""
    echo "2. Or use SSH:"
    echo "   git remote set-url origin git@github.com:$GITHUB_USERNAME/expense-manager.git"
    echo "   git push -u origin main"
fi
