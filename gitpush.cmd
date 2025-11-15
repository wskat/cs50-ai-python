@echo off
rem gitpush.cmd - Small helper to add, commit, push or create branch
rem Usage: run from repository root (or the script's folder). Runs in cmd.exe

setlocal
pushd %~dp0

echo Repository folder: %CD%

:menu
echo.
echo 1) Add all changes, commit (prompt for message), push current branch
echo 2) Create new branch and push (set upstream)
echo 3) Show remote info and status (safe check)
echo 4) Exit
set /p choice=Choose [1-4]: 

if "%choice%"=="1" goto addcommit
if "%choice%"=="2" goto createbranch
if "%choice%"=="3" goto remotestatus
if "%choice%"=="4" goto end

echo Invalid choice. Try again.
goto menu

:addcommit
echo.
echo You chose: Add, commit, push
set /p msg=Enter commit message (leave empty to create an empty commit): 
if "%msg%"=="" (
    echo Creating empty commit...
    git commit --allow-empty -m "chore: empty commit"
) else (
    echo Staging all changes...
    git add -A
    echo Committing with message: %msg%
    git commit -m "%msg%"
)
echo Pushing to origin (current branch)...
git push origin HEAD
goto end

:createbranch
echo.
set /p branch=Enter new branch name: 
if "%branch%"=="" (
    echo Branch name cannot be empty.
    goto end
) 
echo Creating and switching to branch %branch%...
git checkout -b %branch%
echo Pushing and setting upstream...
git push -u origin %branch%
goto end

:remotestatus
echo.
echo Remote URLs:
git remote -v
echo.
echo Git status:
git status
goto end

:end
popd
endlocal
