#!/usr/bin/env bash
# PreToolUse-hook (Bash) voor de subagents ado-reviewer en gh-reviewer: laat alleen git-leescommando's toe.
#   Toegestaan: git fetch origin [<branch> ...], git diff, git log, git show, git rev-parse, git status.
#   Geblokkeerd: al het andere, shell-operatoren (; & | > < ` $( ), git -c/-C, en opties die schrijven
#   of iets uitvoeren (--output, --ext-diff, --textconv, ook afgekort of tussen aanhalingstekens).
#   Met --allow-gh-read (gh-reviewer) ook: een issue en zijn comments lezen met gh api. Alleen een vast pad en
#   --paginate, want opties als -X, -f, -F en --input maken van gh api een schrijfactie.
# Wordt niet in .claude/settings.json geregistreerd, maar in de frontmatter van de agents in .claude/agents.
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
read_hook_input

allow_gh_read=0
allowed="git fetch origin, git diff, git log, git show, git rev-parse en git status"
if [[ "${1:-}" == "--allow-gh-read" ]]; then
  allow_gh_read=1
  allowed="$allowed, en gh api om een issue of zijn comments te lezen"
fi

cmd="$(json_field command)"
# Overtollige spaties aan begin en eind negeren.
cmd="${cmd#"${cmd%%[![:space:]]*}"}"
cmd="${cmd%"${cmd##*[![:space:]]}"}"

deny() {
  block "Geblokkeerd voor de reviewer: $1 Alleen $allowed zijn toegestaan, zonder shell-operatoren."
}

[[ -z "$cmd" ]] && deny "leeg commando."
if [[ "$cmd" == *$'\n'* || "$cmd" =~ [\;\&\|\<\>\`] || "$cmd" == *'$('* ]]; then
  deny "shell-operatoren, omleidingen en meerdere commando's zijn niet toegestaan."
fi

if [[ "$cmd" =~ ^git[[:space:]]+fetch([[:space:]]+(-q|--quiet|--prune))*[[:space:]]+origin([[:space:]]+[A-Za-z0-9._/][A-Za-z0-9._/-]*)*$ ]]; then
  exit 0
fi
if [[ "$cmd" =~ ^git[[:space:]]+(diff|log|show|rev-parse|status)([[:space:]]|$) ]]; then
  # Met aanhalingstekens, \, {} of * maakt de shell van deze tekst een andere optie dan hier staat.
  if [[ "$cmd" =~ [^A-Za-z0-9[:space:]._/:@~^=,+%#-] ]]; then
    deny "gebruik bij git geen aanhalingstekens of andere speciale tekens."
  fi
  # Git accepteert ook afkortingen: --outp is --output.
  if [[ "$cmd" =~ [[:space:]]--(ou|ext|textc) ]]; then
    deny "deze optie kan schrijven of iets uitvoeren."
  fi
  exit 0
fi
if [[ $allow_gh_read -eq 1 ]]; then
  issue_path='repos/(\{owner\}/\{repo\}|[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/issues/[0-9]+(/comments(\?per_page=[0-9]+)?)?'
  gh_read="^gh[[:space:]]+api([[:space:]]+--paginate)?[[:space:]]+(${issue_path}|'${issue_path}'|\"${issue_path}\")\$"
  [[ "$cmd" =~ $gh_read ]] && exit 0
fi
deny "'$cmd' is geen toegestaan leescommando."
