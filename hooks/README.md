# Hooks voor Claude Code

Hooks zijn scripts die Claude Code automatisch draait bij bepaalde acties. Ze dwingen af wat niet mag mislukken, ook als een instructie of skill vergeten wordt. Dat maakt ze betrouwbaarder dan regels in een Markdown-bestand.

De `PreToolUse`-hooks zijn hekken: ze houden een actie tegen. `verify-dotnet.sh` is een sensor: hij controleert het resultaat en stuurt de agent terug als het niet goed is. Zie [`HARNESS.md`](../HARNESS.md) voor het verschil.

Deze hooks werken alleen in **Claude Code**. De scripts zijn bash en hebben `bash` nodig (macOS, Linux, WSL of Git Bash). `jq` is optioneel; zonder `jq` valt de invoerverwerking terug op `sed`, wat voor gewone paden en commando's volstaat.

| Script | Wanneer | Wat het doet |
| --- | --- | --- |
| `guard-branch.sh` | Voor Edit/Write/MultiEdit/NotebookEdit | Blokkeert wijzigingen op `master`, `main` en `release*`. Detached HEAD (een verse worktree) en mappen zonder git mogen. |
| `guard-git.sh` | Voor Bash | Blokkeert force-push, push naar `master`/`main`/`release*`, een kale `git push` vanaf een beschermde branch, remote branches verwijderen, `reset --hard`, `clean -f`, `checkout -- .` en `branch -D`. |
| `scan-secrets.sh` | Voor Edit/Write/MultiEdit | Blokkeert tekst die op een geheim lijkt: wachtwoord in een connectionstring, account key, private key, AWS-key, JWT of een lange letterlijke `client_secret`/`api_key`/`token`. De waarde zelf wordt nooit getoond. |
| `protect-harness.sh` | Voor Edit/Write/MultiEdit/NotebookEdit en Bash | Blokkeert wijzigingen aan de harness zelf: `.claude/hooks/`, `.claude/settings*.json`, `.github/workflows/` en de paden in `HARNESS_PROTECTED_PATHS` (bijvoorbeeld je architectuurtests). Zo kan een agent die vastloopt op een controle die controle niet aanpassen. |
| `guard-test-weakening.sh` | Voor Edit/Write/MultiEdit | Vraagt jou om bevestiging als een wijziging een test overslaat (`[Skip]`, `Skip = "..."`), waarschuwingen of analyzers uitzet (`#pragma warning disable`, `<NoWarn>`, `severity = none`, `#nullable disable`, ...) of asserts uit een test haalt. Bestaande uitzonderingen in het bestand tellen niet mee. |
| `guard-secret-reads.sh` | Voor Read/Grep/Bash | Blokkeert het lezen van `.env`, certificaten en keys, `local.settings.json`, user secrets, `~/.ssh`, `~/.aws`, `~/.azure` en commando's die tokens of de omgeving tonen. Wat de agent leest, komt in de context en het transcript. |
| `guard-review-bash.sh` | Voor Bash, alleen in de subagent [`ado-reviewer`](../agents/README.md) | Laat alleen git-leescommando's door (`git fetch origin`, `diff`, `log`, `show`, `rev-parse`, `status`), zonder pipes, omleidingen of opties die schrijven of iets uitvoeren. Staat niet in `settings.json`, maar in de frontmatter van de agent. |
| `format-dotnet.sh` | Na Edit/Write/MultiEdit | Past whitespace-opmaak toe op het gewijzigde `.cs`-bestand met `dotnet format whitespace --folder`. Snel en blokkeert nooit. |
| `verify-dotnet.sh` | Stop (als Claude klaar wil zijn) | Bouwt de solution en draait het testcommando dat je instelt. Faalt een van beide, dan mag Claude niet stoppen en krijgt hij de foutregels terug. Draait alleen als er sinds de laatste geslaagde controle code of projectbestanden zijn veranderd, en geeft na 3 blokkades op rij op (zie [verify-dotnet instellen](#verify-dotnet-instellen)). |

`lib.sh` bevat de gedeelde hulpfuncties.

## Installeren

Met het installatiescript van deze repo:

```bash
./install.sh ../mijn-repo --hooks
```

Dat kopieert de scripts naar `.claude/hooks/` en zet `templates/claude-settings.json` als `.claude/settings.json`, als dat bestand nog niet bestaat. Bestaat het al, dan wordt het niet aangeraakt en moet je het `hooks`-blok uit het sjabloon er zelf in zetten. Controleer daarna met `/hooks` in Claude Code dat de hooks geladen zijn.

Handmatig: kopieer de map `hooks/` naar `.claude/hooks/` in je repo (en laat de scripts uitvoerbaar) en voeg het blok uit [`templates/claude-settings.json`](../templates/claude-settings.json) toe aan `.claude/settings.json`. Wil je ze alleen voor jezelf, zet het blok dan in `~/.claude/settings.json` of `.claude/settings.local.json`.

## verify-dotnet instellen

Zonder instellingen bouwt `verify-dotnet.sh` de eerste `*.slnx` (of `*.sln`) in de root en draait hij geen tests. Stel het testcommando in met omgevingsvariabelen, het handigst in het blok `env` van `.claude/settings.json` in de doelrepo:

```json
{
  "env": {
    "VERIFY_DOTNET_TEST_CMD": "dotnet test --project tests/Acme.UnitTests --no-build"
  }
}
```

| Variabele | Standaard | Betekenis |
| --- | --- | --- |
| `VERIFY_DOTNET_SOLUTION` | eerste `*.slnx`, anders `*.sln` | Solution die gebouwd wordt |
| `VERIFY_DOTNET_BUILD_CMD` | `dotnet build <solution> --nologo -v quiet -tl:off` | Eigen buildcommando |
| `VERIFY_DOTNET_TEST_CMD` | leeg (alleen bouwen) | Testcommando, draait na een geslaagde build |
| `VERIFY_DOTNET_MAX_BLOCKS` | `3` | Blokkades op rij voordat de hook opgeeft en jou waarschuwt |

Houd de controle snel. De hook draait elke keer dat Claude wil stoppen nadat er iets veranderd is, dus kies unit- en architectuurtests en laat integratietests met Docker aan CI over. Gebruik `--no-build`, want de build is dan al gedaan.

Hoe de hook kosten en lussen beperkt:

- Hij onthoudt een vingerafdruk van HEAD plus de niet-gecommitte wijzigingen aan `.cs`, `.csproj`, `.props`, `.targets`, `.sln(x)`, `.razor`, `.cshtml`, `.editorconfig` en `global.json` (in `$TMPDIR/claude-verify-dotnet`, buiten de repo). Is die gelijk aan de laatste geslaagde controle, dan doet hij niets.
- Bij de eerste beurt van een sessie zonder wijzigingen bouwt hij niet: wat gecommit is, is aan CI.
- De foutuitvoer is ingekort tot de foutregels (maximaal 30 voor de build, 40 voor de tests), zodat een rode build de context niet volstopt.
- Na `VERIFY_DOTNET_MAX_BLOCKS` blokkades op rij laat hij Claude stoppen en toont hij jou een melding. Claude Code heeft zelf ook een grens (8 keer op rij), maar die ligt hoger dan nodig.
- Staat de SDK uit `global.json` alleen in `%LOCALAPPDATA%\Microsoft\dotnet` (installatie zonder adminrechten), dan zet de hook die map voor in het `PATH`.

## Per repo instellen

Net als bij `verify-dotnet` gaat dit via het blok `env` in `.claude/settings.json`:

| Variabele | Hook | Betekenis |
| --- | --- | --- |
| `HARNESS_PROTECTED_PATHS` | `protect-harness.sh` | Extra beschermde paden, globs relatief aan de root, gescheiden door spatie, `:` of `;`. Een `*` matcht ook over mappen heen: `tests/Acme.ArchitectureTests/*` |
| `TEST_WEAKENING_MODE` | `guard-test-weakening.sh` | `ask` (standaard): jij bevestigt of weigert. `deny`: altijd blokkeren. Gebruik `deny` voor onbewaakte runs, want hoe `ask` zich gedraagt met `--dangerously-skip-permissions` is niet gedocumenteerd. In `claude -p` wordt een `ask` zonder antwoord geweigerd. |
| `SECRET_READ_PATTERNS` | `guard-secret-reads.sh` | Extra patronen voor bestanden met geheimen, op bestandsnaam of pad: `appsettings.Local.json *.tfvars` |

## Uitzetten

Per sessie, met een omgevingsvariabele:

| Variabele | Effect |
| --- | --- |
| `ALLOW_PROTECTED_BRANCH_EDITS=1` | `guard-branch.sh` laat alles toe |
| `SKIP_SECRET_SCAN=1` | `scan-secrets.sh` laat alles toe |
| `SKIP_DOTNET_FORMAT=1` | `format-dotnet.sh` doet niets |
| `SKIP_DOTNET_VERIFY=1` | `verify-dotnet.sh` doet niets |
| `ALLOW_HARNESS_EDITS=1` | `protect-harness.sh` laat alles toe |
| `ALLOW_TEST_WEAKENING=1` | `guard-test-weakening.sh` laat alles toe |
| `ALLOW_SECRET_READS=1` | `guard-secret-reads.sh` laat alles toe |

Zet deze variabelen zelf, in je shell voordat je Claude Code start. Ze staan bewust niet in `.claude/settings.json`: dat bestand is beschermd door `protect-harness.sh`, zodat de agent zijn eigen controles niet kan uitzetten.

`guard-git.sh` heeft geen schakelaar: vraag Claude het commando niet uit te voeren en draai het zelf in je terminal.

## Aandachtspunten

- Een blokkerende hook moet met **exit 2** eindigen. Exit 1 blokkeert niets; dat is een bekende valkuil.
- `scan-secrets.sh` is een vangnet met een paar patronen. Het vervangt geen echte scanner in je pijplijn.
- `format-dotnet.sh` regelt alleen whitespace uit de `.editorconfig`. Stijl- en analyzerregels controleer je nog met `dotnet format --verify-no-changes`, zoals de skills doen.
- `guard-git.sh` kijkt naar de tekst van het commando. Een commit-bericht dat een geblokkeerd commando letterlijk bevat, kan ten onrechte geblokkeerd worden.
- `protect-harness.sh` en `guard-secret-reads.sh` kijken bij Bash naar de tekst van het commando. Een commando dat een pad zelf opbouwt (variabelen, `find -exec`, een script) zien ze niet. Het zijn drempels, geen sandbox.
- `guard-test-weakening.sh` herkent patronen, geen bedoeling. Minder asserts kan een gewone refactor zijn; daarom vraagt hij standaard in plaats van te blokkeren.
- Hooks draaien met dezelfde rechten als Claude Code zelf. Installeer alleen hooks die je begrijpt.
