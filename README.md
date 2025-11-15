# wskat — Git helper information

This repository contains several small helper scripts and a lightweight CI workflow to make routine git tasks easier
on Windows and in PowerShell Core.

Project overview
- Purpose: provide safe, easily-invoked helpers for common workflows (add, commit, push, create branch) and a
	non-destructive status check suitable for CI.
- Primary users: developers on Windows using `cmd.exe` or PowerShell, and CI pipelines that run PowerShell Core.
- Design goals: small, explicit behavior; safe defaults; non-interactive options for automation; logging and dry-run support.

Included tools

- `gitpush.cmd` — a simple `cmd.exe` batch helper with an interactive menu; now supports `--dry-run` and `--gpg` flags.
- `gitpush.ps1` — an enhanced PowerShell helper with better error handling, `-DryRun`, `-LogFile`, and `-GpgSign` options,
	and both interactive and non-interactive modes to support CI usage.

Quick usage examples (PowerShell / pwsh):

```powershell
cd D:\Github\wskat
# safe status check
powershell -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action Status

# non-interactive commit + push with logging
powershell -NoProfile -ExecutionPolicy Bypass -File .\gitpush.ps1 -Action AddCommit -Message "chore: update" -LogFile .\logs\gitpush.log

# dry-run (no changes), optionally gpg sign on real runs
.\gitpush.ps1 -Action AddCommit -Message "feat: add" -DryRun
.\gitpush.ps1 -Action AddCommit -Message "feat: add" -GpgSign -LogFile .\logs\gitpush.log
```

Using the batch helper (cmd.exe):

```cmd
cd /d D:\Github\wskat
gitpush.cmd --dry-run --gpg --message "chore: quick test"
```

Logs
- The PowerShell helper writes logs to `logs/gitpush.log` by default. The `logs/` folder is ignored by `.gitignore`.


Notes
- Use `Status` to inspect remotes and working copy without making changes (recommended for CI).
- The PowerShell script is recommended for automation because it returns non-zero exit codes on failure and
	supports logging and dry-run.

Contributions
- This helper is intentionally small. If you'd like additional features (sign-off, CI-based auto-merge, pre-push
	validations), open an issue or request and I'll help implement them.


