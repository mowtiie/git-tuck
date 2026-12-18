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

`init` backs up the files you pick. Run `git tuck` after adding more, and after that every commit backs up automatically.

| Command | Purpose |
|---|---|
| `git tuck add <path>` / `remove <path>` | Change what is backed up |
| `git tuck status` / `list` / `log` | See what is included and changed |
| `git tuck restore [computer] [path...]` | Get files back |
| `git tuck doctor` | Find problems |
| `git tuck help` | All commands |

## Encryption

Optional, and needs [age](https://github.com/FiloSottile/age#installation). Answer `y` to "Encrypt backups" in `setup`.

- Tuck creates a key at `~/.git-tuck/key.txt`. **Keep a copy of it (a password manager works). Without it, backups cannot be restored.**
- On another computer, give `setup` the path to that key file.
- File contents are encrypted. File names are not.
- If `age` or the key is missing, backups stop. They are never saved unencrypted.
- Turned encryption on after backing up? Old backups stay readable. `git tuck seal` replaces them with one encrypted backup of the current files.

## Notes

- Backups are not encrypted unless you turn that on. Use a private destination.
- Files that look like secrets are skipped. The check is basic.
- Backup only, not two-way sync.
