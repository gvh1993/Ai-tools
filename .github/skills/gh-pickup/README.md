# Skill: gh-pickup

Pakt een GitHub-issue op, van plan tot PR. Met jou erbij, of zonder toezicht als je het issue vooraf hebt vrijgegeven.

```
/gh-pickup 12                # met toezicht, met checkpoints
/gh-pickup 12 --unattended   # onbeheerd, bijvoorbeeld 's nachts in een cloudsessie
```

## Twee modi, dezelfde beslissingen

De mens beslist in beide modi over dezelfde dingen. Alleen het moment verschilt.

| Beslissing | Met toezicht | Onbeheerd |
| --- | --- | --- |
| Is het plan goed? | Tijdens de run, na fase 1 | Vooraf, met [`/gh-refine`](../gh-refine/README.md) en het label `ready-for-agent`. Zonder plan: achteraf, in de PR (zie [Alleen requirements](#alleen-requirements)) |
| Onduidelijkheid onderweg | De agent vraagt het in de chat | De agent stopt, stelt de vraag op het issue en zet `needs-input` |
| Werkt het echt? | Jij test vóór de PR | Jij test op de draft-PR |
| Mag het naar de standaardbranch? | Jij merget | Jij merget |

```mermaid
flowchart TD
    start(["/gh-pickup 12 --unattended"]) --> check{"Vrijgegeven door iemand<br/>met schrijfrechten?"}
    check -- "nee" --> stop["Vraag op het issue,<br/>label needs-input"]
    check -- "ja, met plan" --> base["Branch en baseline"]
    check -- "ja, zonder plan" --> refine["Zelf verfijnen<br/>uit de requirements"]
    refine -- "gedrag niet beschreven" --> stop
    refine --> base
    base --> s0["Slice 0: scenario's<br/>rood om de goede reden"]
    s0 --> slice["Slices, elk geverifieerd"]
    slice -- "plan geeft geen antwoord,<br/>of 3x dezelfde fout" --> stop
    slice --> review["Review in schone context<br/>gh-reviewer"]
    review -- "blokkerend" --> slice
    review --> pr["Draft-PR met bewijs<br/>en testscenario's"]
    pr --> human{"Jij: reviewen,<br/>testen, mergen"}
```

## Alleen requirements

Je kunt `/gh-refine` overslaan. Dan schrijf jij de requirements, en beoordeel je de PR:

1. Schrijf zelf het issue, bijvoorbeeld met het sjabloon [`requirements.md`](https://github.com/gvh1993/Ai-tools/blob/main/templates/requirements.md): doel, gewenst gedrag, buiten scope en wanneer het klaar is.
2. Zet het label `ready-for-agent`. Dat betekent nu: deze requirements zijn af. Bestaat het label nog niet, maak het dan aan bij *Issues > Labels*.
3. Start `/gh-pickup <n> --unattended`.
4. De agent verfijnt, bouwt en levert een draft-PR. Bovenaan staat hoe hij elke requirement heeft gelezen en wat hij heeft aangenomen.

Laten de requirements gedrag open, dan stelt de agent zijn vragen op het issue en bouwt hij niets. Beantwoord ze en zet het label opnieuw. Technische keuzes met een duidelijk patroon in de repo maakt hij zelf.

**Wat je inlevert:** je ziet pas in de PR of de agent je goed begreep. Klopt zijn uitleg niet, dan is de hele run voor niets geweest. Gebruik daarom `/gh-refine` voor werk met veel keuzes.

## Wat onbeheerd wordt gecontroleerd

Vóór de eerste regel code: het issue heeft het label `ready-for-agent`, het is gezet door iemand met schrijfrechten, het plan komt van iemand met schrijfrechten en is na het label niet meer gewijzigd (zonder plan: het issue is geschreven door iemand met schrijfrechten), en er is nog niemand mee bezig. Faalt één punt, dan stopt de agent.

Dat is nodig omdat issues in een publieke repo door iedereen te beschrijven zijn. Zonder die controle is een comment met een vals plan genoeg om een agent aan het werk te zetten.

**Beperking:** deze regels staan in een prompt, en een model kan een prompt verkeerd volgen. Zorg daarom ook voor grenzen die niet van de skill afhangen: branchbescherming op de standaardbranch met een verplichte PR en groene CI, geen productiegeheimen in de omgeving, en waar het kan de [hooks](../../../hooks/README.md) uit deze repo.

## Bugs

Er is geen aparte variant voor bugs. Bij een bug is slice 0 een reproductietest die eerst moet falen, en heet de branch `bugfix/<n>`.

## Vereisten

- `gh`, ingelogd, met schrijfrechten op de repo. Geen MCP-server.
- Een omgeving waarin de repo bouwt en test. In een cloudsessie van Claude Code is de .NET SDK niet standaard aanwezig; installeer die in het setupscript van de omgeving.
- `CLAUDE.md` of `.github/copilot-instructions.md` met de echte build- en testcommando's. Die gaan vóór de commando's in de skill.
- Voor de review in een schone context: de subagent [`gh-reviewer`](../../../agents/README.md), die het installatiescript meekopieert.

## Tips

- Start met één klein issue per nacht. Zie [`docs/workflow.md`](https://github.com/gvh1993/Ai-tools/blob/main/docs/workflow.md).
- Lees 's ochtends eerst *Afwijkingen en aannames* in de PR. Staat daar veel, dan was het plan niet scherp genoeg.
