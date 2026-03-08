# =============================================
# INHMN. Website — GitHub Pages Publisher
# Run this from your "Yuto Website" folder
# =============================================

$TOKEN = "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"
$REPO_NAME = "inhmn-website"
$HEADERS = @{ Authorization = "token $TOKEN"; "User-Agent" = "INHMN-Publisher" }

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "  INHMN. Website -> GitHub Pages" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Get GitHub username
Write-Host "Authenticating with GitHub..." -ForegroundColor Yellow
$userInfo = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers $HEADERS
$USER = $userInfo.login
Write-Host "  Logged in as: $USER" -ForegroundColor Green

# 2. Create GitHub repository
Write-Host "Creating repository '$REPO_NAME'..." -ForegroundColor Yellow
try {
    $body = @{ name = $REPO_NAME; description = "INHMN. Automotive Photography"; private = $false; auto_init = $false } | ConvertTo-Json
    $repo = Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" -Headers $HEADERS -Body $body -ContentType "application/json"
    Write-Host "  Repository created: $($repo.html_url)" -ForegroundColor Green
} catch {
    Write-Host "  Repository already exists, continuing..." -ForegroundColor Yellow
}

# 3. Set up git
Write-Host "Setting up git..." -ForegroundColor Yellow
git config --global user.email "paul.402.772@gmail.com"
git config --global user.name "INHMN Photography"

if (-not (Test-Path ".git")) {
    git init
}

git branch -M main 2>$null
git remote remove origin 2>$null
git remote add origin "https://$($USER):$($TOKEN)@github.com/$USER/$REPO_NAME.git"

# 4. Commit all files
Write-Host "Staging all website files..." -ForegroundColor Yellow
git add .
git commit -m "Publish INHMN. photography website" --allow-empty

# 5. Push
Write-Host "Pushing to GitHub..." -ForegroundColor Yellow
git push -u origin main --force

# 6. Enable GitHub Pages
Write-Host "Enabling GitHub Pages..." -ForegroundColor Yellow
try {
    $pagesBody = '{"source":{"branch":"main","path":"/"}}'
    Invoke-RestMethod -Method Post -Uri "https://api.github.com/repos/$USER/$REPO_NAME/pages" -Headers $HEADERS -Body $pagesBody -ContentType "application/json" | Out-Null
} catch {
    # Pages may already be enabled
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "  ALL DONE!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Your website will be live at:" -ForegroundColor White
Write-Host ""
Write-Host "  https://$USER.github.io/$REPO_NAME/" -ForegroundColor Cyan
Write-Host ""
Write-Host "  (GitHub takes 1-2 minutes to deploy)" -ForegroundColor Gray
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
