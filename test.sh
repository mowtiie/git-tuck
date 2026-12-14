#!/bin/sh
# End-to-end test in a throwaway home folder.
SOURCE=$(cd "$(dirname "$0")" && pwd)/git-tuck
T=$(mktemp -d)
export HOME="$T/home" TUCK_SYNC=1 GIT_CONFIG_NOSYSTEM=1
unset TUCK_HOME XDG_CONFIG_HOME
mkdir -p "$HOME"
git config --global user.name tester
git config --global user.email tester@example.com
git config --global init.defaultBranch main

FAILED=0
check() {
    label=$1
    shift
    if "$@" >"$T/out" 2>&1; then echo "pass  $label"; else echo "FAIL  $label"; sed 's/^/      /' "$T/out"; FAILED=1; fi
}
not() { ! "$@"; }
has() { "$@" 2>&1 | grep -q -e "$EXPECT"; }
in_backup() { git --git-dir="$T/remote.git" ls-tree -r --name-only "$1" | grep -Fxq -e "$2"; }

check "setup creates a folder destination" sh -c "printf 'pc1\nAGENTS.md\nsomebot\n' | sh '$SOURCE' setup '$T/remote.git'"
git init -q "$T/my app" && cd "$T/my app" || exit 1
printf 'exit 0\n' | sed '1i #!/bin/sh' > .git/hooks/post-commit
chmod +x .git/hooks/post-commit
echo rules > AGENTS.md
mkdir "my specs" && echo one > "my specs/a b.md"
check "init" git tuck init
check "add a path with spaces" git tuck add "my specs/"
echo TOKEN=1 > "my specs/.env"
echo "-----BEGIN RSA PRIVATE KEY-----" > "my specs/note.txt"
check "first backup" git tuck
check "file is in the backup" in_backup my-app/pc1 "my specs/a b.md"
check "env file is skipped" not in_backup my-app/pc1 "my specs/.env"
check "private key is skipped" not in_backup my-app/pc1 "my specs/note.txt"
check "tucked files are hidden" test -z "$(git status --porcelain)"
rm "my specs/.env" "my specs/note.txt"

check "tucked file cannot be committed" sh -c 'git add -f AGENTS.md && ! git commit -qm x'
git reset -q
echo code > main.txt && git add main.txt
check "blocked words stop a commit" not git commit -qm "x
Co-Authored-By: SomeBot <b@example.com>"
echo two >> "my specs/a b.md"
check "normal commit works" git commit -qm "first"
check "commit backs up, even after an existing hook's exit" sh -c "git --git-dir='$T/remote.git' show 'my-app/pc1:my specs/a b.md' | grep -q two"

mv "$T/remote.git" "$T/offline.git"
echo three >> AGENTS.md
echo more >> main.txt
check "commit works offline" git commit -qam offline
EXPECT="only on this computer"; check "status reports unpushed work" has git tuck status
EXPECT="FIX"; check "doctor reports problems" has git tuck doctor
mv "$T/offline.git" "$T/remote.git"
check "push catches up" git tuck
check "doctor passes" git tuck doctor

git init -q "$T/other/my app" && cd "$T/other/my app" || exit 1
check "duplicate project name is refused" not git tuck init
cd "$T/my app" || exit 1

FIRST_HOME=$HOME
export HOME="$T/home2"
mkdir -p "$HOME"
git config --global init.defaultBranch main
git config --global user.name tester
git config --global user.email tester@example.com
check "setup on a second computer" sh -c "printf 'pc2\nAGENTS.md\n\n' | sh '$SOURCE' setup '$T/remote.git'"
git init -q "$T/new/my app" && cd "$T/new/my app" || exit 1
check "init before restore" git tuck init
EXPECT=pc1; check "computers are listed" has git tuck computers
check "restore from the old computer" git tuck restore pc1
check "files came back" grep -q two "my specs/a b.md"
check "file list was merged" grep -qx "my specs" .tuck
check "backup from the new computer" git tuck

export HOME="$FIRST_HOME"
rm -rf "$HOME/.git-tuck/store.git"
check "setup again after losing the local store" sh -c "printf '\n\n\n' | sh '$SOURCE' setup '$T/remote.git'"
git init -q "$T/again/my app" && cd "$T/again/my app" || exit 1
git tuck init >/dev/null 2>&1
check "old backup cannot be replaced by an empty one" not git tuck
check "restore own backup" git tuck restore
check "push after restore" git tuck

old=$(date +%Y-%m-%d)
echo broken > AGENTS.md
check "restore keeps your file by default" sh -c 'git tuck restore AGENTS.md && grep -qx broken AGENTS.md'
check "restore one file by date" git tuck restore AGENTS.md --from "$old" --overwrite
check "file was replaced" grep -q three AGENTS.md
check "replaced copy was saved" sh -c "grep -rqx broken '$HOME/.git-tuck/saved'"
check "path traversal is refused" not git tuck add ../x
(cd "my specs" && git tuck add extra.md >/dev/null 2>&1)
check "add from a subfolder" grep -qx "my specs/extra.md" .tuck
check "remove" git tuck remove "my specs/extra.md"
printf 'AGENTS.md' > .tuck
git tuck add notes.md >/dev/null 2>&1
check "add to a list with no final newline" grep -qx notes.md .tuck
check "uninstall" git tuck uninstall --all
check "hooks are cleaned" not grep -rq git-tuck .git/hooks

[ -n "${KEEP:-}" ] && echo "$T" || rm -rf "$T"
exit $FAILED
