#!/usr/bin/env bash
# PreToolUse-hook (Bash en PowerShell): blokkeert riskante git-commando's.
#   - push met --force/-f of +<branch>, push naar master/main/release, elke push terwijl een beschermde branch is uitgecheckt, push --all/--mirror
#   - push --delete, reset --hard, clean -f, checkout ., checkout -f, restore ., stash drop/clear, branch -D
# Dit is een vangnet tegen vergissingen, geen slot: de echte grens is branchbescherming op de server.
# Vraag de gebruiker het commando zelf uit te voeren als het echt nodig is.
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
read_hook_input

cmd="$(json_field command)"
# Alleen commando's met git erin zijn interessant.
[[ "$cmd" == *git* ]] || exit 0

# Breng verschillende schrijfwijzen terug tot 'git <subcommando> <argumenten>':
# meer regels, aanhalingstekens, omleidingen zoals 2>&1, en algemene opties zoals -C <map>.
# Tekst met een spatie tussen aanhalingstekens, zoals een commitbericht, is geen commando en wordt 'text'.
cmd="${cmd//$'\\\n'/ }"
cmd="${cmd//$'\n'/;}"
cmd="$(sed -E \
  -e 's/"([^"[:space:]]*)"/\1/g' \
  -e 's/"[^"]*"/text/g' \
  -e "s/'([^'[:space:]]*)'/\1/g" \
  -e "s/'[^']*'/text/g" \
  -e 's/[0-9]*>+(&[0-9]+|[[:space:]]*[^[:space:]|;&]+)//g' \
  -e 's/git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|--(git-dir|work-tree|namespace)[[:space:]]+[^[:space:]]+|-[^[:space:]]+))+/git/g' \
  <<< "$cmd")"

args='[^|;&]*'                 # de rest van hetzelfde commando
end='([[:space:]|;&)]|$)'      # einde van een woord

# runs_git <regex>: voert het commando git uit met een subcommando en argumenten die hierop passen?
runs_git() { grep -Eq "git[[:space:]]+$1" <<< "$cmd"; }

if runs_git "push${args}[[:space:]](-[a-zA-Z]*f|--force|--mirror|\+)"; then
  block "Geblokkeerd: force-push is niet toegestaan. Vraag de gebruiker dit zelf te doen als het echt nodig is."
fi
if runs_git "push${args}([[:space:]]--all${end}|[[:space:]:](refs/heads/)?${PROTECTED_BRANCHES}${end})"; then
  block "Geblokkeerd: pushen naar master, main of een release-branch is niet toegestaan. Push een feature- of bugfix-branch en maak een PR."
fi
if runs_git "push${args}[[:space:]](--delete|-d${end}|:[^[:space:]]+)"; then
  block "Geblokkeerd: remote branches verwijderen is niet toegestaan zonder toestemming van de gebruiker."
fi
if runs_git "reset${args}[[:space:]]--hard" ||
  runs_git "clean${args}[[:space:]](-[a-zA-Z]*f|--force)" ||
  runs_git "(checkout|switch)${args}[[:space:]](-f|--force|--discard-changes)${end}" ||
  runs_git "checkout${args}[[:space:]]\./?${end}" ||
  runs_git "restore([[:space:]]+(--source=[^[:space:]]+|--))*[[:space:]]+\./?${end}" ||
  runs_git "restore${args}[[:space:]](--worktree|-W)${args}[[:space:]]\./?${end}" ||
  runs_git "stash[[:space:]]+(drop|clear)" ||
  runs_git "branch${args}[[:space:]](-[a-zA-Z]*[Df]|--force)"; then
  block "Geblokkeerd: dit commando kan werk onherstelbaar wissen (zoals reset --hard, clean -f, checkout ., restore ., stash clear of branch -D). Vraag de gebruiker om toestemming of om het zelf uit te voeren."
fi
# Een push zonder branchnaam pusht de branch die is uitgecheckt.
branch="$(current_branch)"
if runs_git "push" && is_protected_branch "$branch"; then
  block "Geblokkeerd: niet pushen terwijl de beschermde branch '$branch' is uitgecheckt. Ga eerst naar je eigen branch, in een apart commando."
fi
if runs_git "(switch|checkout)[[:space:]]+${PROTECTED_BRANCHES}${end}.*git[[:space:]]+push"; then
  block "Geblokkeerd: dit commando gaat naar een beschermde branch en pusht daarna."
fi
exit 0
