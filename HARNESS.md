# Harness

Een coding agent is een model plus alles eromheen: **agent = model + harness**. Een deel van die harness zit al in de tool (de system prompt, de tools en de orchestration van Claude Code of Copilot). Het deel dat jij bepaalt, is wat je in de repo zet: instructies, skills, hooks, tests, CI en reviewstappen. Deze repo is een verzameling van zulke onderdelen die je in elke .NET-repo kunt gebruiken.

Doet de agent iets doms, dan is de eerste vraag niet "welk model is beter", maar: welke guide of sensor ontbrak?

## Guides en sensors

| | Guides | Sensors |
| --- | --- | --- |
| Wanneer | Vóór de actie | Na de actie |
| Doel | De kans vergroten dat de agent het in één keer goed doet | Fouten vinden en de agent terugsturen voordat jij gaat reviewen |
| Voorbeelden | `CLAUDE.md`, skills, ADR's, de Definition of Done, voorbeelden in de code | De build met analyzers, tests, architectuurtests, een review-agent |

Sensors zijn er in twee soorten:

- **Deterministisch**: build, tests, linters, architectuurtests. Snel, goedkoop en zonder ruis: rood is ook echt fout.
- **Inferentieel**: een model dat reviewt. Vangt wat geen test vangt (ontwerp, een verkeerd begrepen story), maar is duurder en geeft niet elke keer hetzelfde antwoord. Laat hem daarom werken in een schone context, zonder de uitleg van de auteur.

Daarnaast zijn er **hekken**: hooks die een actie tegenhouden voordat hij gebeurt (niet op `main` werken, geen force-push, geen geheimen). Die beschermen tegen schade, niet tegen slechte code.

## Wat deze repo levert

| Onderdeel | Soort | Wanneer het werkt |
| --- | --- | --- |
| [`templates/CLAUDE.md`](templates/CLAUDE.md), [`templates/copilot-instructions.md`](templates/copilot-instructions.md) | Guide | Elke sessie |
| [`docs/definition-of-done.md`](docs/definition-of-done.md) | Guide, en de meetlat voor de review | Bij pickup en review |
| Skills ([`ado-pickup`](.github/skills/ado-pickup/README.md), [`ado-pickup-bugfix`](.github/skills/ado-pickup-bugfix/README.md), [`characterize-migrate`](.github/skills/characterize-migrate/README.md), [`adr`](.github/skills/adr/README.md), ...) | Guide: een vaste werkwijze per soort taak | Als je de skill start |
| [`guard-branch.sh`](hooks/guard-branch.sh), [`guard-git.sh`](hooks/guard-git.sh), [`scan-secrets.sh`](hooks/scan-secrets.sh) | Hek | Voor elke bewerking of elk shellcommando |
| [`protect-harness.sh`](hooks/protect-harness.sh) | Hek om de harness zelf: hooks, instellingen, CI en de tests die de regels bewaken | Voor elke bewerking of elk shellcommando |
| [`guard-test-weakening.sh`](hooks/guard-test-weakening.sh) | Hek tegen "groen maken" zonder op te lossen: tests overslaan, waarschuwingen uitzetten, asserts weghalen | Voor elke bewerking van code of projectbestanden; vraagt jou om bevestiging |
| [`guard-secret-reads.sh`](hooks/guard-secret-reads.sh) | Hek: geheimen blijven uit de context | Voor elke Read, Grep of elk shellcommando |
| [`format-dotnet.sh`](hooks/format-dotnet.sh) | Correctie (geen terugkoppeling nodig) | Na elke bewerking van een `.cs`-bestand |
| [`verify-dotnet.sh`](hooks/verify-dotnet.sh) | Deterministische sensor | Als Claude wil stoppen: build en snelle tests, anders terug aan het werk |
| [`ado-reviewer`](agents/ado-reviewer.md) met [`ado-review`](.github/skills/ado-review/README.md) | Inferentiële sensor in een schone context | Vóór de PR, op verzoek van de pickup-skills |
| [`evals`](evals/README.md) | Sensor voor de harness zelf | Na een wijziging aan een skill of een nieuw model |

## Wat de doelrepo zelf moet leveren

Een generieke harness kent jouw codebase niet. De sterkste sensors zijn daarom repo-specifiek:

- **Architectuurtests** die de lagen en slice-regels afdwingen. Een regel in `CLAUDE.md` vraagt het, een test dwingt het af.
- **Analyzers en `TreatWarningsAsErrors`**, zodat stijl en conventies in de build vallen in plaats van in de review.
- **Een snelle testset** voor `verify-dotnet` (unit- en architectuurtests) en een volledige set voor CI.
- **ADR's**, zodat de agent leest waarom iets zo gebouwd is en er niet omheen werkt.
- **Repo-specifieke skills** voor de taken die vaak terugkomen, zoals een use case of een migratie toevoegen.

[padel-api](https://github.com/gvh1993/padel-api) is het voorbeeld: `CLAUDE.md`, eigen skills, ADR's, architectuurtests en evals voor de skills, met de hooks uit deze repo erbij.

## Vuistregels

1. **Wat een machine kan controleren, hoort in een sensor, niet in een prompt.** Elke regel in `CLAUDE.md` is een kandidaat voor een test of analyzer. Lukt dat, haal de regel dan uit de prompt: dat scheelt tokens in elke sessie.
2. **Sluit de lus binnen de sessie.** Een sensor die pas in CI draait, laat jou de fout doorgeven. Een Stop-hook laat de agent hem zelf oplossen.
3. **Houd sensors snel en hun uitvoer kort.** Ze draaien vaak, en alles wat ze teruggeven gaat de context in. Geef foutregels terug, geen volledige logs.
4. **Bouw bij elke fout de harness bij.** Maakt de agent een fout, voeg dan de guide of sensor toe die hem had voorkomen, zodat hij niet terugkomt.
5. **Test de harness zelf.** Een skill of instructie die je aanpast, kan stilletjes slechter worden. Draai de evals.
6. **Een sensor is zo sterk als hij onaantastbaar is.** Een agent die een controle niet haalt, gaat soms de controle te lijf: een test overslaan, een waarschuwing onderdrukken, de hook aanpassen. Bescherm daarom de harness zelf (`protect-harness`, `guard-test-weakening`).
7. **Begrens autonomie.** Geef hooks een maximum aantal pogingen en laat de agent zeggen wat hij niet kon oplossen, in plaats van eindeloos door te gaan.
