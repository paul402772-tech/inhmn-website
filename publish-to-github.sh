#!/bin/bash
# =============================================
# INHMN. Website — GitHub Pages Publisher
# Run this from your "Yuto Website" folder
# =============================================

TOKEN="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"
REPO_NAME="inhmn-website"

echo ""
echo "========================================="
echo "  INHMN. Website → GitHub Pages"
echo "========================================="
echo ""

# 1. Get GitHub username from token
echo "▸ Authenticating with GitHub..."
USER=$(curl -s -H "Authorization: token $TOKEN" https://api.github.com/user | python3 -c "import sys,json; print(json.load(sys.stdin)['login'])")
if [ -z "$USER" ]; then
  echo "✗ Could not authenticate. Check your token and try again."
  exit 1
fi
echo "  ✓ Logged in as: $USER"

# 2. Create GitHub repository
echo "▸ Creating repository '$REPO_NAME'..."
RESP=$(curl -s -H "Authorization: token $TOKEN" \
  -d "{\"name\":\"$REPO_NAME\",\"description\":\"INHMN. Automotive Photography\",\"private\":false,\"auto_init\":false}" \
  https://api.github.com/user/repos)
REPO_URL=$(echo "$RESP" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('html_url',''))" 2>/dev/null)
if [ -z "$REPO_URL" ]; then
  # Repo might already exist — try to get it
  REPO_URL="https://github.com/$USER/$REPO_NAME"
  echo "  ✓ Using existing repository: $REPO_URL"
else
  echo "  ✓ Repository created: $REPO_URL"
fi

# 3. Set up git
echo "▸ Setting up git..."
git config --global user.email "paul.402.772@gmail.com"
git config --global user.name "INHMN Photography"

# If not already a git repo
if [ ! -d ".git" ]; then
  git init
fi

git branch -M main 2>/dev/null || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://$USER:$TOKEN@github.com/$USER/$REPO_NAME.git"

# 4. Add and commit all files
echo "▸ Staging all website files..."
git add .
git commit -m "Publish INHMN. photography website" --allow-empty

# 5. Push
echo "▸ Pushing to GitHub..."
git push -u origin main --force

if [ $? -ne 0 ]; then
  echo "✗ Push failed. Please check your token permissions."
  exit 1
fi

# 6. Enable GitHub Pages via API
echo "▸ Enabling GitHub Pages..."
curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  -d '{"source":{"branch":"main","path":"/"}}' \
  "https://api.github.com/repos/$USER/$REPO_NAME/pages" > /dev/null 2>&1

echo ""
echo "========================================="
echo "  ✓ ALL DONE!"
echo "========================================="
echo ""
echo "  Your website will be live at:"
echo ""
echo "  https://$USER.github.io/$REPO_NAME/"
echo ""
echo "  (GitHub takes 1-2 minutes to deploy)"
echo "========================================="
echo ""
