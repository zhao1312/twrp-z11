@echo off
chcp 65001 >nul
echo ============================================
echo   TWRP Z11 - Push to GitHub
echo ============================================
echo.

set REPO_URL=https://github.com/zhao1312/twrp-z11.git

echo Target repo: %REPO_URL%
echo.
echo If this is wrong, edit this file and change REPO_URL
echo.

cd /d "C:\Users\Administrator\WorkBuddy\2026-07-14-12-41-55\twrp_repo"

echo Adding remote...
git remote remove origin 2>nul
git remote add origin %REPO_URL%

echo.
echo Pushing to GitHub (recovery.img is 48MB, may take a few minutes)...
git push -u origin main

echo.
if %errorlevel% equ 0 (
    echo ============================================
    echo   Push successful!
    echo ============================================
    echo.
    echo Next steps:
    echo   1. Go to your repo on GitHub
    echo   2. Click "Actions" tab
    echo   3. Click "Build TWRP for XTC Z11"
    echo   4. Click "Run workflow" button
    echo   5. Wait 1-3 hours for the build
    echo   6. Download from Releases page
) else (
    echo ============================================
    echo   Push failed! Check the error above.
    echo ============================================
    echo.
    echo Common fixes:
    echo   - Make sure you created an EMPTY repo on GitHub (no README)
    echo   - Make sure the repo URL is correct
    echo   - You may need: git credential-manager configure
)

echo.
pause
