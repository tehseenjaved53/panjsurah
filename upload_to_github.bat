@echo off
setlocal
echo ========================================================
echo        PanjSurah GitHub Repository Upload Tool
echo ========================================================
echo.
echo Please create a new empty repository on https://github.com/new
echo (Do NOT add README or .gitignore when creating the repo on GitHub)
echo.
set /p REPO_URL="Enter your GitHub Repository URL (e.g. https://github.com/username/panjsurah.git): "

if "%REPO_URL%"=="" (
    echo Error: No URL provided. Exiting.
    pause
    exit /b 1
)

echo.
echo Setting remote origin to: %REPO_URL%
git remote remove origin >nul 2>&1
git remote add origin %REPO_URL%
git branch -M main

echo.
echo Pushing code to GitHub...
git push -u origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo  SUCCESS! Your PanjSurah project is now uploaded to Git!
    echo ========================================================
) else (
    echo.
    echo PUSH FAILED. Please check your GitHub permissions or URL.
)

pause
