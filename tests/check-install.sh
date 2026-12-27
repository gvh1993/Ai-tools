#!/usr/bin/env bash
# Controleert een doelrepo waarin net is geïnstalleerd voor GitHub, met hooks en sjablonen en alle plaatshouders ingevuld.
# Gebruik: tests/check-install.sh <doelrepo>
set -uo pipefail

tests="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$1" || exit 1

failures=0
fail() {
  echo "FOUT: $1"
  failures=$((failures + 1))
}

for skill in gh-refine gh-pickup gh-review gh-pr-followup adr characterize-migrate; do
  [[ -f ".claude/skills/$skill/SKILL.md" ]] || fail ".claude/skills/$skill/SKILL.md ontbreekt"
done
# Copilot leest .claude/skills ook, dus een tweede kopie zou elke skill dubbel tonen.
[[ -e .github/skills ]] && fail "skills staan ook in .github/skills"
for file in .claude/agents/gh-reviewer.md .claude/settings.json .claude/hooks/.gitattributes \
  .github/copilot-instructions.md .github/ISSUE_TEMPLATE/requirements.md docs/definition-of-done.md CLAUDE.md; do
  [[ -f "$file" ]] || fail "$file ontbreekt"
done

ado_files="$(find .github .claude .vscode -name 'ado-*' -o -name mcp.json 2>/dev/null)"
[[ -z "$ado_files" ]] || fail "onderdelen voor Azure DevOps geïnstalleerd: $ado_files"
grep -q 'ado-' CLAUDE.md && fail "CLAUDE.md noemt skills voor Azure DevOps"

open="$(grep -rlE '<(solution|excluded-category)>' --include=SKILL.md --include=definition-of-done.md --include=copilot-instructions.md .github .claude docs)"
[[ -z "$open" ]] || fail "plaatshouders niet ingevuld in: $open"

# Elke relatieve link in een skill moet naar een bestaand bestand wijzen.
while IFS=: read -r file link; do
  target="${link#*](}"
  target="${target%)}"
  [[ -e "$(dirname "$file")/$target" ]] || fail "dode link in $file: $target"
done < <(grep -roE --include=SKILL.md '\]\(\.\.?/[^)#]+\)' .claude/skills)

"$tests/test-hooks.sh" .claude/hooks || fail "de geïnstalleerde hooks werken niet"

if [[ $failures -gt 0 ]]; then
  echo "$failures controle(s) mislukt."
  exit 1
fi
echo "Installatie is in orde."
