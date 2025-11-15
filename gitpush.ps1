<#
  gitpush.ps1 - Enhanced PowerShell git helper

  Features added:
  - Non-interactive and interactive modes (same as before)
  - `-DryRun` switch: show actions without executing git commands
  - `-LogFile` parameter: append action and output to a logfile (defaults to ./gitpush.log)
  - `-GpgSign` switch: pass `-S` to `git commit` when set

  Usage examples:
    .\gitpush.ps1 -Action Status
    .\gitpush.ps1 -Action AddCommit -Message "chore: update" -LogFile .\logs\gitpush.log
    .\gitpush.ps1 -Action AddCommit -Message "feat: add" -GpgSign -DryRun
#>

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('Menu','AddCommit','CreateBranch','Status','Help')]
    [string]$Action = 'Menu',

    [Parameter(Mandatory=$false)]
    [string]$Message,

    [Parameter(Mandatory=$false)]
    [string]$Branch,

    [Parameter(Mandatory=$false)]
    [switch]$DryRun,

        [Parameter(Mandatory=$false)]
        [string]$LogFile = '.\logs\gitpush.log',

    [Parameter(Mandatory=$false)]
    [switch]$GpgSign
)

function Write-Log([string]$Text){
    $ts = (Get-Date).ToString('s')
    $line = "[$ts] $Text"
    Write-Host $line
    if($LogFile){
        try{
            $dir = Split-Path -Path $LogFile -Parent
            if($dir -and -not (Test-Path $dir)){
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
            }
            Add-Content -Path $LogFile -Value $line
        } catch{
            Write-Warning "Failed to write log: $_"
        }
    }
}

function Invoke-Git([string[]]$Args){
    $cmd = "git " + ($Args -join ' ')
    Write-Log "CMD: $cmd"
    if($DryRun){
        Write-Log "Dry-run: not executing"
        return 0
    }
    try{
        # Use direct invocation to be compatible with Windows PowerShell and PowerShell Core
        $output = & git @Args 2>&1
        if($output){ Add-Content -Path $LogFile -Value $output }
        $exit = $LASTEXITCODE
        if($exit -ne 0){
            Write-Log "git exited with code $exit"
            throw "git command failed: $cmd"
        }
        return $exit
    } catch{
        Add-Content -Path $LogFile -Value ("ERROR: $_")
        throw $_
    }
}

function Show-Menu{
    Clear-Host
    Write-Log "Repository folder: $(Get-Location)"
    Write-Log "1) Add all changes, commit (prompt for message), push current branch"
    Write-Log "2) Create new branch and push (set upstream)"
    Write-Log "3) Show remote info and status (safe check)"
    Write-Log "4) Exit"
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
    Invoke-AddCommitNonInteractive -msg $msg
}

function Invoke-CreateBranchInteractive{
    $b = Read-Host 'Enter new branch name'
    if([string]::IsNullOrWhiteSpace($b)){
        Write-Log 'Branch name cannot be empty.'; return
    }
    Invoke-CreateBranchNonInteractive -b $b
}

function Invoke-AddCommitNonInteractive([string]$msg){
    $commitArgs = @()
    if([string]::IsNullOrWhiteSpace($msg)){
        Write-Log 'Creating empty commit...'
        $commitArgs = @('commit','--allow-empty','-m','"chore: empty commit"')
    } else {
        Write-Log 'Staging all changes...'
        Invoke-Git @('add','-A')
        Write-Log "Committing with message: $msg"
        $commitArgs = @('commit','-m',"$msg")
    }
    if($GpgSign){ $commitArgs += '-S' }
    Invoke-Git $commitArgs
    Write-Log 'Pushing to origin (current branch)...'
    Invoke-Git @('push','origin','HEAD')
}

function Invoke-CreateBranchNonInteractive([string]$b){
    if([string]::IsNullOrWhiteSpace($b)){ Write-Log 'Branch name required.'; throw 'Branch name required' }
    Invoke-Git @('checkout','-b',$b)
    Invoke-Git @('push','-u','origin',$b)
}

function Invoke-Status{
    Write-Log 'Remote URLs:'
    $remoteOut = & git remote -v 2>&1
    Add-Content -Path $LogFile -Value $remoteOut
    Write-Host $remoteOut
    Write-Log "`nGit status:"
    $statusOut = & git status 2>&1
    Add-Content -Path $LogFile -Value $statusOut
    Write-Host $statusOut
}

try{
    switch($Action){
        'Menu' { Show-Menu }
        'AddCommit' { Invoke-AddCommitNonInteractive -msg $Message }
        'CreateBranch' { Invoke-CreateBranchNonInteractive -b $Branch }
        'Status' { Invoke-Status }
        'Help' { Get-Help -Detailed; exit 0 }
        default { Show-Menu }
    }
} catch {
    Write-Log "Error: $_"
    exit 1
}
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
