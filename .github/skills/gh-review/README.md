# Skill: gh-review

Beoordeelt een GitHub pull request, of een branch waar nog geen PR voor is, alleen-lezen en levert een reviewrapport als tekst.

```
/gh-review 34                    # een bestaande PR
/gh-review --branch feature/12   # een branch zonder PR
```

[`gh-pickup`](../gh-pickup/README.md) gebruikt de branch-modus vóór de PR, in een schone context, via de subagent [`gh-reviewer`](../../../agents/README.md). Zo beoordeelt niet dezelfde sessie die de code schreef haar eigen werk.

## Wat je krijgt

Een samenvatting, een advies, bevindingen per ernst, een toets tegen de Definition of Done, en een lijst van wat niet is beoordeeld. Nieuw ten opzichte van [`ado-review`](../ado-review/README.md) is **Zelf bekijken**: de twee of drie plekken die jouw aandacht het meest nodig hebben. Dat helpt als je 's ochtends meerdere PR's van agents hebt liggen.

## Wat de skill bewust niet doet

- **Niets schrijven.** Geen comments, reviews of goedkeuring op GitHub, en geen lokale wijzigingen.
- **Geen code uitvoeren.** Een PR kan van iedereen komen; de skill leest de code alleen.
- **Niet beslissen.** Een rapport zonder bevindingen is geen garantie dat de PR goed is.

## Vereisten

`gh`, ingelogd, en een checkout van de repo. Geen MCP-server en geen plaatshouders. De review is zo goed als de afspraken waartegen hij toetst: zorg voor een gevulde `CLAUDE.md` of `.github/copilot-instructions.md` en een `docs/definition-of-done.md`.
