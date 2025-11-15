<#
.SYNOPSIS
  Lightweight git helper for interactive or scripted use.

.DESCRIPTION
  `gitpush.ps1` provides add/commit/push, create-branch, and status checks with
  better error handling and options suitable for running in PowerShell (pwsh).

.EXAMPLES
  # Interactive menu
  .\gitpush.ps1

  # Non-interactive: show remote and status
  .\gitpush.ps1 -Action Status

  # Non-interactive: commit all with message and push
  .\gitpush.ps1 -Action AddCommit -Message "chore: update"
#>

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('Menu','AddCommit','CreateBranch','Status','Help')]
    [string]$Action = 'Menu',

    [Parameter(Mandatory=$false)]
    [string]$Message,

    [Parameter(Mandatory=$false)]
    [string]$Branch
)

function FailIfLastExitNonZero([string]$Context){
    if($LASTEXITCODE -ne 0){
        Write-Error "$Context failed (exit code $LASTEXITCODE)."
        exit $LASTEXITCODE
    }
}

function Show-Menu{
    Clear-Host
    Write-Host "Repository folder: $(Get-Location)" -ForegroundColor Cyan
    Write-Host "`n1) Add all changes, commit (prompt for message), push current branch"
    Write-Host "2) Create new branch and push (set upstream)"
    Write-Host "3) Show remote info and status (safe check)"
    Write-Host "4) Exit"
    $choice = Read-Host 'Choose [1-4]'
    switch($choice){
        '1' { Invoke-AddCommitInteractive }
        '2' { Invoke-CreateBranchInteractive }
        '3' { Invoke-Status }
        '4' { return }
        default { Write-Warning 'Invalid choice.'; Show-Menu }
    }
}

function Invoke-AddCommitInteractive{
    $msg = Read-Host 'Enter commit message (leave empty to create an empty commit)'
    if([string]::IsNullOrWhiteSpace($msg)){
        Write-Host 'Creating empty commit...' -ForegroundColor Yellow
        git commit --allow-empty -m "chore: empty commit"
        FailIfLastExitNonZero 'git commit --allow-empty'
    } else {
        Write-Host 'Staging all changes...' -ForegroundColor Yellow
        git add -A
        FailIfLastExitNonZero 'git add'
        Write-Host "Committing with message: $msg" -ForegroundColor Yellow
        git commit -m "$msg"
        FailIfLastExitNonZero 'git commit'
    }
    Write-Host 'Pushing to origin (current branch)...' -ForegroundColor Yellow
    git push origin HEAD
    FailIfLastExitNonZero 'git push'
}

function Invoke-CreateBranchInteractive{
    $b = Read-Host 'Enter new branch name'
    if([string]::IsNullOrWhiteSpace($b)){
        Write-Warning 'Branch name cannot be empty.'; return
    }
    git checkout -b $b
    FailIfLastExitNonZero 'git checkout -b'
    git push -u origin $b
    FailIfLastExitNonZero 'git push -u'
}

function Invoke-AddCommitNonInteractive([string]$msg){
    if([string]::IsNullOrWhiteSpace($msg)){
        Write-Host 'Creating empty commit...' -ForegroundColor Yellow
        git commit --allow-empty -m "chore: empty commit"
        FailIfLastExitNonZero 'git commit --allow-empty'
    } else {
        Write-Host 'Staging all changes...' -ForegroundColor Yellow
        git add -A
        FailIfLastExitNonZero 'git add'
        Write-Host "Committing with message: $msg" -ForegroundColor Yellow
        git commit -m "$msg"
        FailIfLastExitNonZero 'git commit'
    }
    Write-Host 'Pushing to origin (current branch)...' -ForegroundColor Yellow
    git push origin HEAD
    FailIfLastExitNonZero 'git push'
}

function Invoke-CreateBranchNonInteractive([string]$b){
    if([string]::IsNullOrWhiteSpace($b)){ Write-Error 'Branch name required.'; exit 2 }
    git checkout -b $b
    FailIfLastExitNonZero 'git checkout -b'
    git push -u origin $b
    FailIfLastExitNonZero 'git push -u'
}

function Invoke-Status{
    try{
        Write-Host 'Remote URLs:' -ForegroundColor Cyan
        git remote -v
        Write-Host "`nGit status:" -ForegroundColor Cyan
        git status
    } catch{
        Write-Error "Failed to show status: $_"
        exit 1
    }
}

switch($Action){
    'Menu' { Show-Menu }
    'AddCommit' { Invoke-AddCommitNonInteractive -msg $Message }
    'CreateBranch' { Invoke-CreateBranchNonInteractive -b $Branch }
    'Status' { Invoke-Status }
    'Help' { Get-Help -Detailed; exit 0 }
    default { Show-Menu }
}
