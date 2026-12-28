# Subagents voor Claude Code

Subagents draaien in een eigen, schone context met een beperkte set tools. Ze werken alleen in **Claude Code**. Het installatiescript zet ze in `.claude/agents/` van de doelrepo.

| Agent | Wat het doet |
| --- | --- |
| [`ado-reviewer`](ado-reviewer.md) | Voert de skill [`ado-review`](../.github/skills/ado-review/README.md) uit met `--branch <naam>`, alleen-lezen. `/ado-pickup` en `/ado-pickup-bugfix` gebruiken hem vóór de PR, zodat niet de sessie die de code schreef haar eigen werk beoordeelt. |
| [`gh-reviewer`](gh-reviewer.md) | Hetzelfde voor GitHub: voert [`gh-review`](../.github/skills/gh-review/README.md) uit met `--branch <naam>`. `/gh-pickup` gebruikt hem vóór de PR. |

## ado-reviewer

- **Tools:** `Read`, `Grep`, `Glob`, `Bash` en `mcp__ado__wit_work_item` (work items lezen). Geen `Edit`, `Write` of schrijftools van ADO.
- **Bash alleen voor git-leescommando's.** Het veld `tools` kan Bash niet beperken tot bepaalde commando's. Daarom staat in de frontmatter een `PreToolUse`-hook, [`guard-review-bash.sh`](../hooks/guard-review-bash.sh), die alleen `git fetch origin`, `git diff`, `git log`, `git show`, `git rev-parse` en `git status` doorlaat, zonder pipes, omleidingen of opties die schrijven of iets uitvoeren. Het installatiescript zet het script (met `lib.sh`) in `.claude/hooks/`.
- **De skill wordt gelezen, niet aangeroepen.** `ado-review` heeft `disable-model-invocation: true`, dus een subagent kan hem niet via de Skill-tool starten. De agent leest `SKILL.md` en volgt die.

## gh-reviewer

Werkt als `ado-reviewer`, zonder MCP-server. Het issue en het goedgekeurde plan leest hij met `gh api`. De hook draait daarvoor met `--allow-gh-read`, die precies twee paden doorlaat (een issue en zijn comments) en geen enkele optie waarmee `gh api` kan schrijven.

Hij controleert eerst zelf of de hook draait, met een onschuldig commando dat geblokkeerd hoort te worden. In een cloudsessie waarin de repo pas later werd toegevoegd, draaide de hook niet en gaf niets dat aan (28 december 2026).

## Aandachtspunten voor beide

- **Naam van de MCP-server (alleen `ado-reviewer`).** `mcp__ado__wit_work_item` gaat uit van een server die in Claude Code `ado` heet (in `.mcp.json` of je user-config). Heet hij anders, pas de naam in `tools` aan. Gebruik geen `mcp__ado__*`: daarmee krijgt de reviewer ook de schrijftools. Zonder deze tool reviewt de agent alleen de diff en meldt hij dat de acceptatiecriteria niet getoetst zijn.
- **Workspace trust.** Hooks in de frontmatter van een agent in het project draaien pas nadat je de map vertrouwt (de trust-dialoog bij het openen). Het script moet uitvoerbaar zijn, anders faalt de hook in plaats van te blokkeren.
- **Geen vervanging van een collega.** Dezelfde soort model met dezelfde instructies heeft deels dezelfde blinde vlekken. De winst is dat de reviewer niet beïnvloed is door de interpretatie van de sessie die de code schreef.

## Gebruik zonder skill

```
Gebruik de subagent ado-reviewer voor branch feature/12345.
```
