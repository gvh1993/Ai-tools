# Tien runs van de AI-fabriek

De [scorecard](scorecard.md) laat zien of een skill zich aan zijn regels houdt. Dit bestand beantwoordt een andere vraag: **levert de fabriek iets op?** Een run is één issue dat met `/gh-pickup <n> --unattended` van requirements naar PR gaat.

## Wanneer is het gelukt?

Vastgelegd op 2 januari 2027, vóór de eerste run. Pas de grens niet aan zodra er resultaten zijn.

**Geslaagd: minstens 7 van de 10 runs zijn goed.** Een run is goed als alle drie kloppen:

1. De PR is gemerged.
2. Er was hooguit één correctieronde nodig.
3. Er is binnen 14 dagen na de merge geen fout in gevonden.

**Levert het ook tijd op?** Dat is een aparte uitkomst. Tel over alle tien runs je eigen tijd op (requirements plus review) en vergelijk die met je schattingen vooraf. Is een PR niet gemerged, tel dan ook je schatting bij je eigen tijd op, want dat werk moet je nog doen.

## Spelregels

- **Elke gestarte run telt mee**, ook als hij vastloopt of stopt. Start je hetzelfde issue opnieuw, dan blijft het dezelfde regel.
- **Vul je schatting in vóór de start.** Achteraf weet je al hoe moeilijk het was, en dan schat je anders.
- **Schrijf zelf de requirements.** Daarom telt de proefrun met [issue 47](https://github.com/gvh1993/dutch-gov-rag/issues/47) niet mee: die requirements schreef Claude.
- **Kies echt werk dat toch moet gebeuren**, zoals tests, refactors, dependency-updates en bugs. Bedenk geen features om aan tien te komen.
- **Alleen eigen repo's.** Dit bestand is openbaar, dus zet er geen werk van een klant in.

## De runs

Tijden zijn in minuten.

| # | Issue | Schatting vooraf | Requirements | Review | Correctierondes | Gestopt of vastgelopen | Uitkomst | Kosten | Fout na de merge | Goed? |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | | | | | | | | | | |
| 2 | | | | | | | | | | |
| 3 | | | | | | | | | | |
| 4 | | | | | | | | | | |
| 5 | | | | | | | | | | |
| 6 | | | | | | | | | | |
| 7 | | | | | | | | | | |
| 8 | | | | | | | | | | |
| 9 | | | | | | | | | | |
| 10 | | | | | | | | | | |

| Kolom | Wat je invult | Wanneer |
| --- | --- | --- |
| Issue | Link naar het issue, met de naam van de repo | Vóór de start |
| Schatting vooraf | Hoe lang je er zelf over zou doen, tot en met een PR met tests, zoals je normaal werkt | Vóór de start |
| Requirements | Tijd om het issue te schrijven, plus tijd om vragen van de agent te beantwoorden | Vóór de start, aanvullen bij vragen |
| Review | Tijd voor lezen, zelf testen en opmerkingen schrijven, over alle rondes samen | Bij de merge of het sluiten |
| Correctierondes | Hoe vaak je de PR hebt teruggestuurd. Een wijziging die je zelf maakt, telt ook als ronde | Bij de merge of het sluiten |
| Gestopt of vastgelopen | `nee`, of `vraag` of `vast` met de reden in een paar woorden | Zodra het gebeurt |
| Uitkomst | `gemerged`, `gesloten` of `geen PR` | Aan het eind |
| Kosten | Het bedrag achter *Estimated cost* bij `/usage`, zie hieronder | Aan het eind van elke sessie, optellen |
| Fout na de merge | `nee`, of een link naar het issue of de fix | 14 dagen na de merge |
| Goed? | `ja` of `nee`, volgens de drie punten hierboven | 14 dagen na de merge, of meteen als het al `nee` is |

**Kosten aflezen:** start elke run in een nieuwe sessie en typ aan het eind `/usage` in de terminal. Claude Code berekent het bedrag uit de tokens tegen de prijs van de API. Met een abonnement is dat [niet wat je betaalt](https://code.claude.com/docs/en/costs), maar je kunt er runs mee vergelijken. Zie je geen bedrag, vul dan `onbekend` in en schat niet.

## Uitkomst

Invullen na tien runs. Tot 14 dagen na de laatste merge is het een voorlopige uitkomst.

| Vraag | Antwoord |
| --- | --- |
| Hoeveel runs waren goed (doel: minstens 7)? | |
| Eigen tijd tegenover de schattingen vooraf | |
| Totale kosten | |
| Waar ging het het vaakst mis? | |
| Wat verandert er daardoor aan de skills of de requirements? | |
