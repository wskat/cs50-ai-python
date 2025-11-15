# wskat — Git helper information

This repository includes small git helper scripts for Windows and PowerShell.

Included tools:

- `gitpush.cmd` — a simple `cmd.exe` batch helper (interactive menu) for add/commit/push and branch creation.
- `gitpush.ps1` — an improved PowerShell version with better error handling and support for non-interactive invocation.

Usage examples (PowerShell / pwsh):

```
cd D:\Github\wskat
powershell -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action Status
powershell -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action AddCommit -Message "chore: update"
powershell -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action CreateBranch -Branch feature/my-branch
```

Notes:
- Use `Status` to safely inspect remotes and working copy without making changes.
- `gitpush.ps1` supports non-interactive options, a `-DryRun` switch, `-LogFile` to record actions, and `-GpgSign` to add `-S` to commits if desired.

See `docs/README.md` for more details.

