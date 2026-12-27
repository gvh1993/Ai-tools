#!/usr/bin/env bash
# PreToolUse-hook (Bash): blokkeert riskante git-commando's.
#   - push met --force/-f of +<branch>, push naar master/main/release, push van een beschermde branch, push --all/--mirror
#   - push --delete, reset --hard, clean -f, checkout ., restore ., branch -D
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
# regels die met \ doorlopen, aanhalingstekens, omleidingen zoals 2>&1, en algemene opties zoals -C <map>.
cmd="${cmd//$'\\\n'/ }"
cmd="$(sed -E \
  -e "s/[\"']//g" \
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
  runs_git "checkout${args}[[:space:]]\.${end}" ||
  runs_git "restore([[:space:]]+(--worktree|-W|--))*[[:space:]]+\.${end}" ||
  runs_git "branch${args}[[:space:]](-[a-zA-Z]*[Df]|--force)"; then
  block "Geblokkeerd: dit commando kan werk onherstelbaar wissen (reset --hard, clean -f, checkout ., restore ., branch -D). Vraag de gebruiker om toestemming of om het zelf uit te voeren."
fi
# Een push zonder branchnaam, of met HEAD, pusht de huidige branch.
if runs_git "push([[:space:]]+-[^[:space:]]+)*([[:space:]]+[^[:space:]|;&-][^[:space:]|;&]*)?([[:space:]]+HEAD)?[[:space:]]*([|;&)]|\$)"; then
  branch="$(current_branch)"
  if [[ -n "$branch" ]] && is_protected_branch "$branch"; then
    block "Geblokkeerd: je staat op de beschermde branch '$branch'. Pushen vanaf deze branch is niet toegestaan."
  fi
fi
exit 0
