# Voorstel: dagritme met agents

> **Status: voorstel.** Er is één proefrun gedaan ([scorecard](../evals/scorecard.md)), verder is deze werkwijze nog niet in de praktijk gemeten. Pas hem aan op wat de eerste weken laten zien (zie [Meten](#meten)).

**In één zin:** agents bouwen terwijl jij er niet bij zit, en jouw tijd gaat naar plannen, beslissen en reviewen.

Het uitgangspunt: **AI stelt voor, code controleert, een mens beslist.** Onbeheerd werken haalt geen beslissing bij je weg, het verplaatst hem. Wat je anders halverwege zou beantwoorden, leg je vooraf vast.

```mermaid
flowchart LR
    subgraph Middag
        refine["/gh-refine<br/>vragen, scenario's, plan"]
    end
    subgraph Avond["Einde dag"]
        approve{"Jij: akkoord,<br/>label ready-for-agent"}
    end
    subgraph Nacht
        pickup["/gh-pickup --unattended<br/>één sessie per issue"]
        ci["CI en gh-reviewer"]
    end
    subgraph Ochtend
        review{"Jij: reviewen,<br/>testen, mergen"}
        followup["/gh-pr-followup"]
    end
    refine --> approve --> pickup --> ci
    ci -- "draft-PR" --> review
    pickup -- "needs-input" --> refine
    review -- "opmerkingen" --> followup --> review
    review -- "patroon gevonden" --> improve["Test, analyzer,<br/>CLAUDE.md of skill"]
```

## De dag

### Ochtend: beslissen

1. **Eerst de vragen** (`needs-input`). Een antwoord kost weinig tijd en maakt een taak weer vrij. Staat `agent-in-progress` er nog terwijl er geen sessie meer loopt, dan is de run afgebroken: haal het label weg, bekijk de branch en geef het issue opnieuw vrij.
2. **Dan de draft-PR's**, de kleinste eerst. Lees *Afwijkingen en aannames*, dan de diff, en doe de handmatige test uit de PR.
3. **Kies één van drie:** mergen, terugsturen met opmerkingen (`/gh-pr-followup`), of sluiten. Sluiten is een normale uitkomst: bij een verkeerd plan is opnieuw beginnen vaak goedkoper dan repareren.

### Overdag: ontwerpen

- Werk zelf, of samen met een agent, aan wat oordeel vraagt: domeinmodel, architectuur, vage bugs, nieuwe techniek.
- Verfijn de issues voor de volgende ronde met `/gh-refine`.
- Een kleine, goedgekeurde taak kan ook overdag draaien, bijvoorbeeld tijdens een overleg. Dan kun je dezelfde dag nog bijsturen. Bewaar de nacht voor taken die langer duren.

### Einde dag: vrijgeven

1. Kies de issues voor vannacht en controleer dat ze niet op elkaar voortbouwen en niet dezelfde bestanden raken.
2. Keur het plan goed. `/gh-refine` zet het op het issue, met het label `ready-for-agent`. Voor klein en duidelijk werk mag je het plan overslaan: schrijf de requirements in een eigen issue en zet zelf het label ([uitleg](../.github/skills/gh-pickup/README.md#alleen-requirements)).
3. Start per issue een eigen sessie (zie [Starten](#starten)).

## Wat wanneer

| Onbeheerd | Met jou erbij |
| --- | --- |
| Afgebakende feature volgens een bestaand patroon | Eerste keer dat een patroon wordt gebruikt |
| Bug met een duidelijke reproductie | Bug die niet te reproduceren is |
| Testsets, testdekking, documentatie | Domeinmodel en architectuurkeuzes |
| Mechanische refactor met goede tests | Refactor van code zonder tests (`/characterize-migrate`) |
| | Autorisatie, cryptografie, onomkeerbare datamigraties |
| | Productie-incidenten |

De vuistregel: **kun je opschrijven hoe je controleert dat het af is, dan kan het onbeheerd.** Lukt dat niet, dan is het issue nog niet klaar.

## Spelregels

1. **Review is de rem, dus stuur daarop.** Start geen nieuwe ronde zolang er PR's van de vorige op jouw review wachten.
2. **Begin met één taak per nacht.** Ga naar twee of drie als je de meeste PR's zonder grote correcties kunt mergen.
3. **Eén issue, één branch, één sessie, één PR.**
4. **Stoppen is geen mislukking.** Een agent die een goede vraag stelt, heeft beter gewerkt dan een agent die gokt.
5. **Een fout die twee keer voorkomt, wordt een regel.** Het liefst een test of analyzerregel, anders een regel in `CLAUDE.md`, en pas daarna een aanpassing aan een skill.
6. **In een team:** jouw nachtproductie is de reviewlast van je collega's. Spreek af hoeveel PR's per dag redelijk is, en review eerst zelf.

## Starten

Vanaf de terminal, per issue een eigen cloudsessie:

```bash
claude --cloud "/gh-pickup 12 --unattended"
claude --cloud "/gh-pickup 15 --unattended"
```

Of start in de app per issue een taak met dezelfde tekst. Wordt het slash-commando daar niet herkend, gebruik dan: *"Lees `.claude/skills/gh-pickup/SKILL.md` en volg die voor issue 12 met `--unattended`."*

De sessie begint met een verse clone van GitHub. De skills moeten dus gecommit en gepusht zijn, op de branch waarvan je start.

## Eenmalig inrichten

- [ ] Installeer de skills in de repo: `./install.sh ../mijn-repo --platform gh --solution "Acme.Shop" --hooks`.
- [ ] `CLAUDE.md` bevat de echte build- en testcommando's.
- [ ] Branchbescherming op de standaardbranch: alleen via een PR en met groene CI. **Dit is de belangrijkste grens**, want deze hangt niet af van wat een model doet.
- [ ] De cloudomgeving kan bouwen en testen. De .NET SDK is in Claude Code op het web niet voorgeïnstalleerd, Docker wel. Installeer de SDK in het setupscript van de omgeving.
- [ ] De omgeving bevat geen productiegeheimen en het netwerk staat niet verder open dan nodig.
- [ ] Reken niet blind op de hooks uit `.claude/settings.json`: in een cloudsessie worden ze alleen geladen als de sessie met één repo is gestart. Voor de hook van `gh-reviewer` geldt een eigen regel ([workspace trust](../agents/README.md#aandachtspunten-voor-beide)); het reviewrapport meldt het als die niet draait.
- [ ] **Bij een klant of werkgever:** er is toestemming dat de code in een externe cloudomgeving wordt verwerkt, en voor welke repo's dat geldt.

De feiten over cloudsessies komen uit de documentatie van Claude Code ([cloudsessies](https://code.claude.com/docs/en/claude-code-on-the-web), [omgevingen](https://code.claude.com/docs/en/cloud-environments)), gelezen in december 2026. Controleer ze als iets anders werkt dan hier staat.

## Meten

Houd per run één regel bij in [`evals/factory-runs.md`](../evals/factory-runs.md). Daar staat ook vooraf wanneer het gelukt is. Na tien runs weet je of de werkwijze iets oplevert. Dit zijn de belangrijkste cijfers:

| Wat | Waarom |
| --- | --- |
| Reviewtijd in minuten, inclusief de handmatige test | Laat zien of je echt tijd wint |
| Aantal correctierondes | Zegt vooral iets over de kwaliteit van het plan |
| Uitkomst: gemerged, gesloten of gestopt met een vraag | Laat zien of de juiste taken onbeheerd draaien |
| Fout die na de merge is gevonden | Laat zien of de review en tests streng genoeg zijn |

Het aantal PR's staat er bewust niet bij: dat meet drukte, geen resultaat.

**Bijsturen:** veel correctierondes betekent scherper verfijnen. Veel gestopte taken met terechte vragen ook. Loopt de reviewtijd op, maak de taken dan kleiner in plaats van er meer te starten.

## En met Azure DevOps?

Het dagritme is hetzelfde, maar de `ado-`skills hebben nog geen onbeheerde modus. `/ado-refine` schrijft niets terug en `/ado-pickup` wacht altijd op akkoord in de chat. Een variant kan hetzelfde idee volgen (plan in een comment, een tag als akkoord), maar ADO heeft een eigen rechtenmodel: wie een tag mag zetten en hoe je dat controleert, moet eerst worden uitgezocht. Het advies is om de GitHub-variant eerst te beproeven.
