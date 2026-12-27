#!/usr/bin/env bash
# Gedeelde hulpfuncties voor de Claude Code hooks. Wordt ge-source'd, niet direct uitgevoerd.
# Een hook krijgt een JSON-object op stdin (tool_name, tool_input, ...).

# Leest stdin één keer in HOOK_INPUT.
read_hook_input() {
  HOOK_INPUT="$(cat)"
}

# json_field <naam>: geeft de waarde van tool_input.<naam> (string) terug, leeg als die ontbreekt.
# Op Windows schrijft jq regeleinden als CRLF, vandaar de tr.
# Gebruikt jq als dat er is, anders een sed-fallback die voor gewone paden en commando's volstaat.
json_field() {
  local name="$1" json_text
  if command -v jq >/dev/null 2>&1 && [[ -z "${HOOKS_FORCE_SED:-}" ]]; then
    printf '%s' "$HOOK_INPUT" | jq -r --arg n "$name" '.tool_input[$n] // empty' 2>/dev/null | tr -d '\r'
  else
    json_text="$(sed -nE 's/.*"'"$name"'"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' <<< "$HOOK_INPUT" | head -n 1)"
    printf '%b' "${json_text//\\\"/\"}"   # %b vervangt \n en \\
  fi
}

# json_top <naam>: geeft een veld op het hoogste niveau van de invoer terug, zoals stop_hook_active; leeg als het ontbreekt.
json_top() {
  local name="$1"
  if command -v jq >/dev/null 2>&1 && [[ -z "${HOOKS_FORCE_SED:-}" ]]; then
    printf '%s' "$HOOK_INPUT" | jq -r --arg n "$name" '.[$n] // empty | tostring' 2>/dev/null | tr -d '\r'
  else
    printf '%s' "$HOOK_INPUT" \
      | sed -nE 's/.*"'"$name"'"[[:space:]]*:[[:space:]]*("(([^"\\]|\\.)*)"|([A-Za-z0-9._-]+)).*/\2\4/p' \
      | head -n 1
  fi
}

# Geeft de naam van de huidige branch van het project, of leeg bij geen git-repo of detached HEAD.
current_branch() {
  local dir="${CLAUDE_PROJECT_DIR:-$PWD}" b
  b="$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
  [[ "$b" == "HEAD" ]] && b=""
  printf '%s' "$b"
}

# Beschermde branches: nooit rechtstreeks op werken of naartoe pushen.
PROTECTED_BRANCHES='(master|main|release([/_-][^[:space:]|;&)]*)?|releases/[^[:space:]|;&)]*)'

is_protected_branch() {
  [[ "$1" =~ ^${PROTECTED_BRANCHES}$ ]]
}

# block <bericht>: stopt de tool-aanroep (exit 2); het bericht gaat naar Claude.
block() {
  printf '%s\n' "$1" >&2
  exit 2
}
