# Hooks voor Claude Code

Hooks zijn scripts die Claude Code automatisch draait bij bepaalde acties. Ze dwingen af wat niet mag mislukken, ook als een instructie of skill vergeten wordt. Dat maakt ze betrouwbaarder dan regels in een Markdown-bestand.

Deze hooks werken alleen in **Claude Code**. De scripts zijn bash en hebben `bash` nodig (macOS, Linux, WSL of Git Bash). `jq` is optioneel; zonder `jq` valt de invoerverwerking terug op `sed`, wat voor gewone paden en commando's volstaat.

| Script | Wanneer | Wat het doet |
| --- | --- | --- |
| `guard-branch.sh` | Voor Edit/Write/MultiEdit/NotebookEdit | Blokkeert wijzigingen op `master`, `main` en `release*`. Detached HEAD (een verse worktree) en mappen zonder git mogen. |
| `guard-git.sh` | Voor Bash en PowerShell | Blokkeert force-push, push naar `master`/`main`/`release*`, elke `git push` terwijl een beschermde branch is uitgecheckt, `push --all` en `--mirror`, remote branches verwijderen, `reset --hard`, `clean -f`, `checkout .`, `checkout -f`, `restore .`, `stash drop`/`clear` en `branch -D`. |
| `scan-secrets.sh` | Voor Edit/Write/MultiEdit | Blokkeert tekst die op een geheim lijkt: wachtwoord in een connectionstring, account key, private key, AWS-key, JWT of een lange letterlijke `client_secret`/`api_key`/`token`. De waarde zelf wordt nooit getoond. |
| `guard-review-bash.sh` | Voor Bash, alleen in de subagents [`ado-reviewer` en `gh-reviewer`](../agents/README.md) | Laat alleen git-leescommando's door (`git fetch origin`, `diff`, `log`, `show`, `rev-parse`, `status`), zonder pipes, omleidingen of opties die schrijven of iets uitvoeren. Met `--allow-gh-read` (voor `gh-reviewer`) ook het lezen van een issue en zijn comments met `gh api`. Staat niet in `settings.json`, maar in de frontmatter van de agent. |
| `format-dotnet.sh` | Na Edit/Write/MultiEdit | Past whitespace-opmaak toe op het gewijzigde `.cs`-bestand met `dotnet format whitespace --folder`. Snel en blokkeert nooit. |
| `verify-dotnet.sh` | Stop (als Claude klaar wil zijn) | Bouwt de solution en draait het testcommando dat je instelt. Faalt een van beide, dan mag Claude niet stoppen en krijgt hij de foutregels terug (zie [verify-dotnet instellen](#verify-dotnet-instellen)). |

`lib.sh` bevat de gedeelde hulpfuncties.

## Installeren

Met het installatiescript van deze repo:

```bash
./install.sh ../mijn-repo --hooks
```

Dat kopieert de scripts naar `.claude/hooks/` en zet `templates/claude-settings.json` als `.claude/settings.json`, als dat bestand nog niet bestaat. Bestaat het al, dan wordt het niet aangeraakt en moet je het `hooks`-blok uit het sjabloon er zelf in zetten. Controleer daarna met `/hooks` in Claude Code dat de hooks geladen zijn.

Handmatig: kopieer de map `hooks/` naar `.claude/hooks/` in je repo (en laat de scripts uitvoerbaar) en voeg het blok uit [`templates/claude-settings.json`](../templates/claude-settings.json) toe aan `.claude/settings.json`. Wil je ze alleen voor jezelf, zet het blok dan in `~/.claude/settings.json` of `.claude/settings.local.json`.

## verify-dotnet instellen

Zonder instellingen bouwt `verify-dotnet.sh` de eerste `*.slnx` (of `*.sln`) in de root en draait hij geen tests. Instellen doe je in het blok `env` van `.claude/settings.json` in de doelrepo:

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

Kies snelle tests en laat integratietests aan CI over: de hook draait elke keer dat Claude wil stoppen nadat er code of projectbestanden zijn veranderd. Is er sinds de laatste geslaagde controle niets veranderd, dan doet hij niets.

De pickup-skills schrijven eerst tests die nog falen. Stopt Claude op dat moment met een vraag, dan kan de hook hem een paar keer terugsturen. Na het maximum laat hij Claude alsnog stoppen.

## Testen

```bash
tests/test-hooks.sh                              # de hooks in deze repo
tests/test-hooks.sh ../mijn-repo/.claude/hooks   # de hooks die ergens geïnstalleerd zijn
```

Laat een hook iets door wat hij had moeten blokkeren, zet dat commando dan eerst als regel in `tests/test-hooks.sh` en pas daarna de hook aan.

## Uitzetten

Per sessie, met een omgevingsvariabele:

| Variabele | Effect |
| --- | --- |
| `ALLOW_PROTECTED_BRANCH_EDITS=1` | `guard-branch.sh` laat alles toe |
| `SKIP_SECRET_SCAN=1` | `scan-secrets.sh` laat alles toe |
| `SKIP_DOTNET_FORMAT=1` | `format-dotnet.sh` doet niets |
| `SKIP_DOTNET_VERIFY=1` | `verify-dotnet.sh` doet niets |

`guard-git.sh` heeft geen schakelaar: vraag Claude het commando niet uit te voeren en draai het zelf in je terminal.

## Aandachtspunten

- Een blokkerende hook moet met **exit 2** eindigen. Exit 1 blokkeert niets; dat is een bekende valkuil.
- `scan-secrets.sh` is een vangnet met een paar patronen. Het vervangt geen echte scanner in je pijplijn.
- `format-dotnet.sh` regelt alleen whitespace uit de `.editorconfig`. Stijl- en analyzerregels controleer je nog met `dotnet format --verify-no-changes`, zoals de skills doen.
- `guard-git.sh` is een vangnet tegen vergissingen, geen slot. Het kijkt naar de tekst van het commando en ziet dus niet wat een alias, een variabele of een script doet. De echte grens is branchbescherming op de server.
- Een commit-bericht dat een geblokkeerd commando letterlijk bevat, kan ten onrechte geblokkeerd worden.
- Hooks draaien met dezelfde rechten als Claude Code zelf. Installeer alleen hooks die je begrijpt.
