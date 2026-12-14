# Tuck

Back up files you keep out of your project's repository (notes, specs, local config) to a private destination of your own.

## Install

Needs Git. On Windows, run these in Git Bash.

```sh
git clone https://github.com/mowtiie/git-tuck.git
sh git-tuck/git-tuck setup
```

Setup asks for:

- **Destination:** a private repository URL, or a folder such as a USB drive or server share. Empty or missing folders are turned into a repository for you. Hosted repositories must already exist.
- **Computer name:** must be different on each computer.
- **Default paths:** tucked in every project (optional).
- **Blocked words:** tool or bot names that must not appear in commit credit lines (optional).

## Use

In each project:

```sh
git tuck init
git tuck
```

After that, commits back up automatically. Run `git tuck` to back up changes made without a commit.

| Command | Purpose |
|---|---|
| `git tuck` | Back up now |
| `git tuck add <path>` / `remove <path>` | Change what is backed up |
| `git tuck list` / `status` / `log` | See files, changes and history |
| `git tuck computers` | See which computers have backups |
| `git tuck restore [computer] [path...]` | Get files back |
| `git tuck doctor` | Find and fix problems |
| `git tuck uninstall [--all]` | Remove hooks (and the command) |
| `git tuck help` | All commands and options |

## Restore

On a new computer, install, then run inside the project:

```sh
git tuck restore
```

If several computers have backups, name one: `git tuck restore old-laptop`.

For an earlier version of one file:

```sh
git tuck restore notes.md --from 2026-12-01 --overwrite
```

Without `--overwrite`, existing files are never replaced. With it, your current copy is saved under `~/.git-tuck/saved` first.

## Good to know

- Backups are **not encrypted**. Use a private destination.
- Files that look like secrets (`.env`, keystores, private keys, common token formats) are skipped. The check is basic.
- This is backup, not two-way sync.
- Projects are identified by the `origin` repository name, or the folder name. Use `git tuck init --name NAME` if two clash.
- With a custom hooks folder (such as Husky), automatic backup and commit checks are off.
