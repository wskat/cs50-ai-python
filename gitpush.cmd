@echo off
rem gitpush.cmd - Small helper to add, commit, push or create branch
rem Usage: run from repository root (or the script's folder). Runs in cmd.exe
rem Supports flags: --dry-run and --gpg (can be passed as args before choosing menu)

setlocal
pushd %~dp0

set DRY=0
set GPG=0
set MSG=

rem parse args for --dry-run and --gpg
:parse_args
IF "%~1"=="" GOTO args_parsed
IF /I "%~1"=="--dry-run" (
    set DRY=1
    shift
    goto parse_args
) else IF /I "%~1"=="--gpg" (
    set GPG=1
    shift
    goto parse_args
) else IF /I "%~1"=="--message" (
    shift
    IF "%~1"=="" (
        set MSG=
    ) ELSE (
        set MSG=%~1
    )
    shift
    goto parse_args
) else (
    rem unknown arg; skip
    shift
    goto parse_args
)

:args_parsed

echo Repository folder: %CD%

:menu
echo.
echo Flags: dry-run=%DRY%  gpg=%GPG%
echo.
echo 1) Add all changes, commit (prompt for message), push current branch
echo 2) Create new branch and push (set upstream)
echo 3) Show remote info and status (safe check)
echo 4) Toggle Dry-Run
echo 5) Toggle GPG-sign
echo 6) Exit
set /p choice=Choose [1-6]: 

if "%choice%"=="1" goto addcommit
if "%choice%"=="2" goto createbranch
if "%choice%"=="3" goto remotestatus
if "%choice%"=="4" goto toggledry
if "%choice%"=="5" goto togglegpg
if "%choice%"=="6" goto end

echo Invalid choice. Try again.
goto menu

rem If MSG was provided via args, run non-interactively
if not "%MSG%"=="" (
    set msg=%MSG%
    goto addcommit_noninteractive
)

:addcommit
echo.
echo You chose: Add, commit, push
set /p msg=Enter commit message (leave empty to create an empty commit): 
if "%msg%"=="" (
    if "%DRY%"=="1" (
        echo [dry-run] git commit --allow-empty -m "chore: empty commit"
    ) else (
        echo Creating empty commit...
        git commit --allow-empty -m "chore: empty commit"
    )
) else (
    echo Staging all changes...
    if "%DRY%"=="1" (
        echo [dry-run] git add -A
        if "%GPG%"=="1" (
            echo [dry-run] git commit -S -m "%msg%"
        ) else (
            echo [dry-run] git commit -m "%msg%"
        )
    ) else (
        git add -A
        if "%GPG%"=="1" (
            echo Committing with message (GPG sign): %msg%
            git commit -S -m "%msg%"
        ) else (
            echo Committing with message: %msg%
            git commit -m "%msg%"
        )
    )
)
echo Pushing to origin (current branch)...
if "%DRY%"=="1" (
    echo [dry-run] git push origin HEAD
) else (
    git push origin HEAD
)
goto end

:addcommit_noninteractive
echo.
echo Non-interactive mode: using message: %msg%
if "%msg%"=="" (
    if "%DRY%"=="1" (
        echo [dry-run] git commit --allow-empty -m "chore: empty commit"
    ) else (
        echo Creating empty commit...
        git commit --allow-empty -m "chore: empty commit"
    )
) else (
    echo Staging all changes...
    if "%DRY%"=="1" (
        echo [dry-run] git add -A
        if "%GPG%"=="1" (
            echo [dry-run] git commit -S -m "%msg%"
        ) else (
            echo [dry-run] git commit -m "%msg%"
        )
    ) else (
        git add -A
        if "%GPG%"=="1" (
            echo Committing with message (GPG sign): %msg%
            git commit -S -m "%msg%"
        ) else (
            echo Committing with message: %msg%
            git commit -m "%msg%"
        )
    )
)
echo Pushing to origin (current branch)...
if "%DRY%"=="1" (
    echo [dry-run] git push origin HEAD
) else (
    git push origin HEAD
)
goto end

:createbranch
echo.
set /p branch=Enter new branch name: 
if "%branch%"=="" (
    echo Branch name cannot be empty.
    goto end
) 
echo Creating and switching to branch %branch%...
if "%DRY%"=="1" (
    echo [dry-run] git checkout -b %branch%
    echo [dry-run] git push -u origin %branch%
) else (
    git checkout -b %branch%
    echo Pushing and setting upstream...
    git push -u origin %branch%
)
goto end

:remotestatus
echo.
echo Remote URLs:
git remote -v
echo.
echo Git status:
git status
goto menu

:toggledry
if "%DRY%"=="1" (
    set DRY=0
    echo Dry-run disabled.
) else (
    set DRY=1
    echo Dry-run enabled.
)
goto menu

:togglegpg
if "%GPG%"=="1" (
    set GPG=0
    echo GPG-sign disabled.
) else (
    set GPG=1
    echo GPG-sign enabled.
)
goto menu

:end
popd
endlocal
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
