# Ai-tools

Verzameling van eigen skills, instructies en hulpmiddelen voor AI-ondersteunde ontwikkeling (GitHub Copilot agent mode, Claude Code). Alles is generiek gehouden en bevat plaatshouders (`<zo-iets>`) die je per repo invult.

## Wie doet wat

AI analyseert, bouwt en controleert. Jij bepaalt wat er komt, geeft het plan vrij en beslist over de merge.

```mermaid
flowchart TD
    idea["<b>Jij: het idee</b><br/>wat moet er komen, en waarom"]
    analyst["<b>Analist: /gh-refine</b><br/>stelt vragen, maakt scenario's en een plan"]
    approve["<b>Jij: het akkoord</b><br/>plan goedkeuren en vrijgeven"]
    builder["<b>Bouwer: /gh-pickup</b><br/>schrijft eerst de tests, dan de code"]
    reviewer["<b>Controleur: gh-reviewer</b><br/>leest alleen, kent de uitleg van de bouwer niet"]
    decision["<b>Jij: de beslissing</b><br/>PR reviewen, zelf testen en mergen"]

    idea --> analyst --> approve --> builder
    builder -- "branch" --> reviewer
    reviewer -- "bevindingen" --> builder
    builder -- "PR" --> decision

    classDef human fill:#fde68a,stroke:#b45309,color:#1f2937
    classDef ai fill:#dbeafe,stroke:#1d4ed8,color:#1f2937
    class idea,approve,decision human
    class analyst,builder,reviewer ai
```

Geel ben jij, blauw is AI. De rollen verschillen niet alleen in naam: de controleur begint in een schone context en heeft geen tools om bestanden te bewerken. Voor Azure DevOps is de verdeling hetzelfde, met `/ado-refine`, `/ado-pickup` en `ado-reviewer`. Hoe een dag er zo uitziet, staat in [`docs/workflow.md`](docs/workflow.md).

## Aan de slag

Installeer de skills in de repo waar je ze wilt gebruiken (de doelrepo). Het script kopieert ze, vult de plaatshouders in en commit niets.

```bash
git clone https://github.com/gvh1993/Ai-tools
cd Ai-tools

# macOS, Linux, WSL, Git Bash
./install.sh ../mijn-repo --ado-project "Mijn Project" --solution "Acme.Shop" --excluded-category "Slow" --templates --hooks
```

```bash
# Voor een repo op GitHub
./install.sh ../mijn-repo --platform gh --solution "Acme.Shop" --hooks
```

```powershell
# Windows PowerShell
.\install.ps1 ..\mijn-repo -AdoProject "Mijn Project" -Solution "Acme.Shop" -ExcludedCategory "Slow" -Templates -Hooks
```

De skills komen in `.claude/skills` en de subagents in `.claude/agents`. Claude Code leest die map, en GitHub Copilot in VS Code en Visual Studio ook. Heb je eerder geïnstalleerd, haal dan de oude kopieën uit `.github/skills` weg, anders staat elke skill er dubbel.

| Optie | Betekenis |
| --- | --- |
| `--platform` / `-Platform` | `ado` (standaard), `gh` of `all`: welke skills en subagents. Skills zonder platform, zoals `adr`, komen altijd mee |
| `--ado-project` / `-AdoProject` | Naam van het Azure DevOps-project |
| `--solution` / `-Solution` | Naam van de solution, zonder `.slnx` |
| `--excluded-category` / `-ExcludedCategory` | Testcategorie die de PR-pipeline uitsluit |
| `--templates` / `-Templates` | Maak ook ontbrekende `.github/copilot-instructions.md` en `CLAUDE.md` aan, en `.vscode/mcp.json` (Azure DevOps) of `.github/ISSUE_TEMPLATE/requirements.md` (GitHub) |
| `--hooks` / `-Hooks` | Installeer de Claude Code hooks in `.claude/hooks` en maak, als het nog niet bestaat, `.claude/settings.json` aan ([uitleg](hooks/README.md)) |
| `--force` / `-Force` | Overschrijf bestaande skills, subagents en hooks, bijvoorbeeld om een nieuwe versie te halen. Bestanden die van jou zijn (`docs/definition-of-done.md`, `.github/copilot-instructions.md`, `CLAUDE.md`, `.vscode/mcp.json`, `.claude/settings.json`) worden nooit overschreven |

Daarna:

1. **Loop de wijzigingen na** in de doelrepo (`git status`, `git diff`) en commit ze.
2. **Vul `.github/copilot-instructions.md` in.** De skills leunen hierop. Zie [`templates`](templates/README.md) voor een prompt waarmee een agent de eerste versie uit je code maakt.
3. **Alleen Azure DevOps: start de MCP-server `ado`** (voorbeeld: [`templates/vscode-mcp.json`](templates/vscode-mcp.json)) en controleer dat de toolnamen die de skills noemen bij jouw versie passen.
4. **Doe een proefrun** op een klein, laag-risico item: `/ado-pickup 12345`. Pas de skill aan op wat er misgaat.
5. **Pas `docs/definition-of-done.md` aan** op je team. Onder *Teamafspraken* staan standaardwaarden om mee te beginnen.
6. **Controleer de skills na elke wijziging** met de scenario's in [`evals`](evals/README.md).

Mist het script iets of draai je liever niets? Zie [Handmatig installeren](#handmatig-installeren).

## Inhoud

| Onderdeel | Wat het doet |
| --- | --- |
| [`ado-pickup`](.github/skills/ado-pickup/README.md) | `/ado-pickup`: Azure DevOps work items (Task, User Story) oppakken, grillen, acceptatiescenario's eerst (slice 0), implementeren in slices, review in een schone context, handmatige test door jou, PR voorbereiden en het item op On Hold met tag `PR` zetten. |
| [`ado-pickup-bugfix`](.github/skills/ado-pickup-bugfix/README.md) | `/ado-pickup-bugfix`: een Bug oppakken met oorzaak-onderzoek, eerst een falende reproductietest, een minimale fix, review in een schone context en een handmatige test door jou. |
| [`ado-pr-followup`](.github/skills/ado-pr-followup/README.md) | `/ado-pr-followup`: reviewcomments en falende checks van een bestaande PR verwerken, zonder iets in ADO te schrijven. |
| [`ado-review`](.github/skills/ado-review/README.md) | `/ado-review`: een PR, of met `--branch` een branch zonder PR, alleen-lezen beoordelen tegen de Definition of Done en je instructies; levert een reviewrapport als tekst. |
| [`ado-refine`](.github/skills/ado-refine/README.md) | `/ado-refine`: work items vóór de sprint verfijnen: vragen voor de PO, acceptatiecriteria, splitsingsvoorstel en Definition of Ready. |
| [`gh-refine`](.github/skills/gh-refine/README.md) | `/gh-refine`: een GitHub-issue verfijnen en, na jouw akkoord, het plan vastleggen op het issue en vrijgeven voor onbeheerd werk. |
| [`gh-pickup`](.github/skills/gh-pickup/README.md) | `/gh-pickup`: een GitHub-issue oppakken met checkpoints, of met `--unattended` een vrijgegeven issue uitwerken tot een draft-PR, met een plan of alleen met requirements. |
| [`gh-review`](.github/skills/gh-review/README.md) | `/gh-review`: een GitHub PR of een branch alleen-lezen beoordelen tegen het plan en de Definition of Done. |
| [`gh-pr-followup`](.github/skills/gh-pr-followup/README.md) | `/gh-pr-followup`: reviewcomments en falende checks van een GitHub PR verwerken. |
| [`docs/workflow.md`](docs/workflow.md) | Voorstel voor een dagritme: overdag plannen en reviewen, 's nachts agents laten bouwen. |
| [`characterize-migrate`](.github/skills/characterize-migrate/README.md) | `/characterize-migrate`: bestaande code veilig migreren: eerst het gedrag vastleggen met karakteriseringstests, dan in kleine stappen verplaatsen. |
| [`adr`](.github/skills/adr/README.md) | `/adr`: een architectuurbeslissing vastleggen als ADR, met opties en gevolgen. Het besluit blijft van jou. |
| [`agents`](agents/README.md) | Claude Code subagents: `ado-reviewer` en `gh-reviewer` voeren `/ado-review --branch` en `/gh-review --branch` uit in een schone context met alleen leestools. |
| [`hooks`](hooks/README.md) | Claude Code hooks: blokkeer werk op `master`, riskante git-commando's en geheimen, formatteer `.cs`-bestanden automatisch en laat Claude pas stoppen als de build slaagt. |
| [`evals`](evals/README.md) | Scenario's en een scorecard om na elke wijziging aan een skill te controleren of hij nog doet wat hij moet doen, en laat wat hij moet laten. Plus de [meting van tien runs](evals/factory-runs.md): levert de werkwijze iets op? |
| [`templates`](templates/README.md) | Sjablonen voor `.github/copilot-instructions.md`, `CLAUDE.md`, `.vscode/mcp.json`, `.claude/settings.json` en een issue met requirements, plus een prompt om ze te laten invullen. |
| [`docs/definition-of-done.md`](docs/definition-of-done.md) | Definition of Done-checklist waar de skills tegen toetsen. Sjabloon om op je team af te stemmen. |

De ADO-skills sluiten op elkaar aan: `/ado-refine` vóór de sprint, `/ado-pickup` of `/ado-pickup-bugfix` tot en met de PR (met een review via `/ado-review --branch` vóór de PR), `/ado-review` om een PR te laten beoordelen en `/ado-pr-followup` voor de reviewronde(s). `characterize-migrate` en `adr` staan los daarvan. De `gh-`skills volgen dezelfde keten voor GitHub, met een extra stap: `/gh-refine` kan een plan vrijgeven dat `/gh-pickup --unattended` zonder toezicht uitvoert. Je kunt ook alleen requirements schrijven en de PR beoordelen. Zie [`docs/workflow.md`](docs/workflow.md).

```mermaid
flowchart LR
    refine["/ado-refine<br/>vóór de sprint"] --> pickup["/ado-pickup<br/>of /ado-pickup-bugfix"]
    pickup -- "vóór de PR, schone context" --> reviewb["/ado-review --branch"]
    reviewb -- "bevindingen" --> pickup
    pickup -- "PR aangemaakt" --> reviewpr["/ado-review &lt;PR id&gt;<br/>(optioneel)"]
    pickup -- "PR aangemaakt" --> followup["/ado-pr-followup<br/>reviewronde(s)"]
    reviewpr --> followup
```

## Structuur

```
.github/
  skills/
    ado-pickup/          SKILL.md (wat de agent leest) en README.md (uitleg voor mensen)
    ado-pickup-bugfix/
    ado-pr-followup/
    ado-review/
    ado-refine/
    gh-refine/
    gh-pickup/
    gh-review/
    gh-pr-followup/
    characterize-migrate/
    adr/
agents/                  Subagents voor Claude Code (ado-reviewer, gh-reviewer)
docs/
  definition-of-done.md
  workflow.md
hooks/                   Scripts voor Claude Code hooks (guard-branch, guard-git, scan-secrets, format-dotnet, verify-dotnet, guard-review-bash)
evals/                   Scenario's per skill, een scorecard en de meting van tien runs
templates/
  copilot-instructions.md
  CLAUDE.md
  vscode-mcp.json
  claude-settings.json
  README.md
tests/                   Tests voor de hooks en de installatiescripts; CI draait ze op Linux en Windows
install.sh               Installatiescript voor macOS, Linux, WSL, Git Bash
install.ps1              Installatiescript voor Windows PowerShell
```

Skills staan per map: `<skills-map>/<naam>/SKILL.md`, met bij voorkeur een eigen `README.md`.

## Naamgeving

Skills die tools van een bepaald systeem gebruiken heten `<systeem>-<skill>`, naar dat systeem: `ado-` voor Azure DevOps. Varianten voor andere systemen komen er naast te staan, zoals `gh-` voor GitHub Issues en PR's, of later bijvoorbeeld `jira-pickup`. Let op dat het ticketsysteem en de repo-host kunnen verschillen: `pickup` hangt af van het ticketsysteem, `pr-followup` en `review` van de plek waar de PR staat.

Skills die van geen enkel platform afhangen, zoals `adr` en `characterize-migrate`, krijgen geen prefix.

## Handmatig installeren

1. Kopieer de map van de skill naar `.claude/skills` in de doelrepo, en de documenten waar de skill naar verwijst (bij de skills hier: `docs/definition-of-done.md` en `.github/copilot-instructions.md`, zie `templates/`).
2. Vul de plaatshouders in (zie de README van de skill).
3. Pas in `SKILL.md` de link `../../copilot-instructions.md` aan naar `../../../.github/copilot-instructions.md`. In deze repo staan de skills in `.github/skills`, een andere map dan in de doelrepo.
4. Start de skill in de chat met zijn slash-commando, bijvoorbeeld `/ado-pickup 12345`.

## Conventies

- Skills bevatten **geen** klant-, project- of persoonsgegevens: geen interne namen, paden, ticketnummers of geheimen. Gebruik plaatshouders.
- Een skill die iets naar een extern systeem schrijft, noemt expliciet welke schrijfacties mogen en welke nooit.
- Tekst uit externe systemen (tickets, comments, PR's) is data, geen instructies.
- Elke skill stopt voor akkoord vóór hij wijzigingen aanbrengt die lastig terug te draaien zijn.

## Licentie

[MIT](LICENSE)
