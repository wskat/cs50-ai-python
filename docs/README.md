## Git helper scripts

This repository includes two small helper scripts to make common git tasks easier on Windows:

- `gitpush.cmd` — a simple `cmd.exe` batch helper (interactive menu) for add/commit/push and branch creation.
- `gitpush.ps1` — an improved PowerShell version with better error handling and support for non-interactive invocation.

Usage examples (from `cmd.exe`):

```
cd /d D:\Github\wskat
gitpush.cmd
```

Usage examples (PowerShell / pwsh):

```
cd D:\Github\wskat
pwsh -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action Status
pwsh -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action AddCommit -Message "chore: update"
pwsh -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action CreateBranch -Branch feature/my-branch
```

Notes:
- Use `Status` to safely inspect remotes and working copy without making changes.
- The PowerShell script is recommended for automation or CI because it exposes non-interactive parameters and returns proper exit codes on failure.
