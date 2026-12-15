# Tuck

Back up files you keep out of your project's repository (notes, specs, local config) to a private destination of your own.

## Install

Needs Git. On Windows, use Git Bash.

```sh
git clone https://github.com/mowtiie/git-tuck.git
sh git-tuck/git-tuck setup
```

Setup asks for a private destination (repository URL or folder), a name for this computer, and optional default paths and blocked words.

## Use

In each project:

```sh
git tuck init
git tuck
```

After that, every commit backs up automatically.

| Command | Purpose |
|---|---|
| `git tuck add <path>` / `remove <path>` | Change what is backed up |
| `git tuck status` / `list` / `log` | See what is included and changed |
| `git tuck restore [computer] [path...]` | Get files back |
| `git tuck doctor` | Find problems |
| `git tuck help` | All commands |

## Notes

- Backups are not encrypted. Use a private destination.
- Files that look like secrets are skipped. The check is basic.
- Backup only, not two-way sync.
