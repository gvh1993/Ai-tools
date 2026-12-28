#!/usr/bin/env bash
# Draait de hooks met voorbeeldinvoer en controleert of ze blokkeren (exit 2) of doorlaten (exit 0).
# Gebruik: tests/test-hooks.sh [map met hooks]   (standaard: hooks/ in deze repo)
set -uo pipefail

hooks="${1:-$(dirname "${BASH_SOURCE[0]}")/../hooks}"
hooks="$(cd "$hooks" && pwd)"
CLAUDE_PROJECT_DIR="$(mktemp -d)"
export CLAUDE_PROJECT_DIR
trap 'rm -rf "$CLAUDE_PROJECT_DIR"' EXIT
git -C "$CLAUDE_PROJECT_DIR" init -q
git -C "$CLAUDE_PROJECT_DIR" -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m init

failures=0

on_branch() { git -C "$CLAUDE_PROJECT_DIR" switch -q -C "$1"; }

# expect <exitcode> <omschrijving> <json> <hook> [argumenten]
expect() {
  local expected="$1" description="$2" json="$3" hook="$4" actual
  shift 4
  # Zonder 'bash' ervoor: zo start Claude Code een hook ook, dus een onbruikbare eerste regel valt hier op.
  "$hooks/$hook" "$@" <<< "$json" >/dev/null 2>&1
  actual=$?
  if [[ $actual -ne $expected ]]; then
    echo "FOUT: $hook gaf exit $actual in plaats van $expected: $description"
    failures=$((failures + 1))
  fi
}

# Zet een commando als tekst in de JSON die een hook krijgt.
command_json() {
  local text="${1//\\/\\\\}"
  text="${text//\"/\\\"}"
  printf '{"tool_input":{"command":"%s"}}' "${text//$'\n'/\\n}"
}
blocks_command() { local hook="$1" cmd="$2"; shift 2; expect 2 "$cmd" "$(command_json "$cmd")" "$hook" "$@"; }
allows_command() { local hook="$1" cmd="$2"; shift 2; expect 0 "$cmd" "$(command_json "$cmd")" "$hook" "$@"; }

echo "guard-git.sh"
on_branch feature/12
while IFS= read -r cmd; do blocks_command guard-git.sh "$cmd"; done <<'COMMANDS'
git push --force
git push -f origin feature/12
git push --force-with-lease
git -C . push --force
git -c core.pager=cat --no-pager push --force
git --git-dir .git push --force
git push origin +feature/12
git push --mirror
git push --all origin
git push origin main
git push origin main; echo done
git push origin "main"
git push origin main 2>&1 | tail -n 5
git push origin HEAD:main
git push origin HEAD:refs/heads/main
git push origin release/1.0
git -c a=b push origin master
git push origin --delete feature/12
git push origin :feature/12
git reset --hard
git reset -q --hard origin/main
git -C src reset --hard
git clean -fd
git clean -d --force
git checkout .
git checkout HEAD -- .
git restore .
git branch -D feature/12
git branch --delete --force feature/12
git checkout -f main
git checkout ./
git switch --discard-changes feature/13
git restore --source=HEAD .
git restore --staged --worktree .
git stash clear
git status && git push --force
git -C "/my folder" push --force
git commit -m "Add text" && git push origin "main" && echo "all done"
git switch main && git merge feature/12 && git push
COMMANDS
blocks_command guard-git.sh $'git push \\\n  --force'
blocks_command guard-git.sh $'git push origin main\necho done'
blocks_command guard-git.sh $'git switch main\ngit push'
allows_command guard-git.sh $'git commit -m "Add a guard\n\nIt blocks git push --force."'
while IFS= read -r cmd; do allows_command guard-git.sh "$cmd"; done <<'COMMANDS'
git status
git push
git push -u origin feature/12
git push -u origin HEAD 2>&1
git push origin feature/main-menu
git push origin feature/fix-main
git push origin feature/12 && git switch main
git reset --soft HEAD~1
git clean -n
git checkout -b feature/13
git checkout -- src/Program.cs
git restore --staged .
git restore ./src/Program.cs
git branch -d feature/12
git commit -m "Explain why git push --force is blocked"
grep -rn 'git push origin main' docs
dotnet build
COMMANDS

on_branch main
while IFS= read -r cmd; do blocks_command guard-git.sh "$cmd"; done <<'COMMANDS'
git push
git push -q
git push origin
git push -u origin HEAD
git push origin -u
git push origin @
git push 2>&1
git push; echo done
COMMANDS
allows_command guard-git.sh "git pull"

echo "guard-branch.sh"
edit='{"tool_input":{"file_path":"src/Program.cs"}}'
on_branch main
expect 2 "wijziging op main" "$edit" guard-branch.sh
on_branch release/1.0
expect 2 "wijziging op release/1.0" "$edit" guard-branch.sh
on_branch feature/12
expect 0 "wijziging op feature/12" "$edit" guard-branch.sh

echo "scan-secrets.sh"
# In delen geschreven, zodat een scanner deze verzonnen waarden niet voor echte geheimen aanziet.
expect 2 "connectionstring" '{"tool_input":{"content":"Host=db;Pass''word=verzonnen1"}}' scan-secrets.sh
expect 2 "AWS-key" '{"tool_input":{"content":"AK''IAABCDEFGHIJKLMNOP"}}' scan-secrets.sh
expect 2 "private key" '{"tool_input":{"content":"-----BEGIN RSA PRI''VATE KEY-----"}}' scan-secrets.sh
expect 0 "plaatshouder" '{"tool_input":{"content":"Host=db;Password=<password>"}}' scan-secrets.sh
expect 0 "wachtwoord dat niet in de code staat" '{"tool_input":{"content":"var password = GetPassword(); options.Password = settings.Password;"}}' scan-secrets.sh
expect 0 "geheim weghalen" '{"tool_input":{"old_string":"\"Host=db;Pass''word=verzonnen1\"","new_string":"settings"}}' scan-secrets.sh
expect 0 "gewone code" '{"tool_input":{"content":"var total = a + b;"}}' scan-secrets.sh

echo "guard-review-bash.sh"
issue='gh api repos/{owner}/{repo}/issues/12'
while IFS= read -r cmd; do allows_command guard-review-bash.sh "$cmd" --allow-gh-read; done <<COMMANDS
git diff origin/main...origin/feature/12
git fetch origin feature/12
git log --oneline -n 20 origin/main..origin/feature/12
git show origin/feature/12:src/Program.cs
git diff --stat HEAD~2 -- src/Acme.Api
$issue
gh api --paginate "repos/{owner}/{repo}/issues/12/comments?per_page=100"
COMMANDS
while IFS= read -r cmd; do blocks_command guard-review-bash.sh "$cmd" --allow-gh-read; done <<COMMANDS
git push
git diff --output=file.txt
git diff --outp=file.txt
git diff "--output=file.txt"
git log '--output=file.txt'
git diff --out\\put=file.txt
git diff {--output=file.txt,HEAD}
git diff --ext-diff
git show --textconv
git diff *
git fetch --upload-pack=program origin
git log | sh
git status; rm file.txt
$issue -X DELETE
$issue/comments -f body=hello
gh api repos/{owner}/{repo}/pulls/12/merge
rm file.txt
COMMANDS
blocks_command guard-review-bash.sh "$issue"

echo "verify-dotnet.sh"
# Een nagemaakte dotnet: 'build' faalt als er een bestand broken-build is, 'test' als er een bestand broken-test is.
export TMPDIR="$CLAUDE_PROJECT_DIR/.git/tmp"
mkdir -p "$TMPDIR/bin"
cat > "$TMPDIR/bin/dotnet" <<'DOTNET'
#!/usr/bin/env bash
[[ -f "broken-$1" ]] || exit 0
echo "Program.cs(1,1): error CS0001: verzonnen fout"
exit 1
DOTNET
chmod +x "$TMPDIR/bin/dotnet"
PATH="$TMPDIR/bin:$PATH"
cd "$CLAUDE_PROJECT_DIR" || exit 1
touch Acme.slnx
git add Acme.slnx
git -c user.name=test -c user.email=test@example.com commit -q -m solution
git update-ref refs/remotes/origin/HEAD HEAD

first='{"stop_hook_active":false}'
again='{"stop_hook_active":true}'
touch broken-build
expect 0 "niets veranderd, dus niet bouwen" "$first" verify-dotnet.sh
echo "class Program;" > Program.cs
expect 2 "build faalt, nieuw bestand" "$first" verify-dotnet.sh
git add Program.cs
git -c user.name=test -c user.email=test@example.com commit -q -m program
expect 2 "build faalt, 1e keer, alles gecommit" "$first" verify-dotnet.sh
expect 2 "build faalt, 2e keer" "$again" verify-dotnet.sh
expect 2 "build faalt, 3e keer" "$again" verify-dotnet.sh
expect 0 "build faalt, maar het maximum is bereikt" "$again" verify-dotnet.sh
SKIP_DOTNET_VERIFY=1 expect 0 "uitgezet" "$first" verify-dotnet.sh
rm broken-build
touch broken-test
VERIFY_DOTNET_TEST_CMD="dotnet test" expect 2 "test faalt" "$first" verify-dotnet.sh
expect 0 "build slaagt, geen testcommando ingesteld" "$first" verify-dotnet.sh
touch broken-build
expect 0 "niets veranderd sinds de geslaagde controle" "$first" verify-dotnet.sh
echo "class Other;" > Program.cs
expect 2 "weer veranderd, dus weer bouwen" "$first" verify-dotnet.sh

if [[ $failures -gt 0 ]]; then
  echo "$failures controle(s) mislukt."
  exit 1
fi
echo "Alle controles geslaagd."
