# Skill: gh-pr-followup

Verwerkt de reviewcomments en falende checks van een GitHub PR, na jouw akkoord op de aanpak.

```
/gh-pr-followup 34
```

## Werkwijze

1. **Inventariseren (alleen lezen):** comments, reviews en checks ophalen, elk punt classificeren en een aanpak met conceptantwoord voorstellen. Daarna stopt de skill.
2. **Verwerken (na akkoord):** fixes per slice, verifiëren, en pushen naar de bestaande branch na akkoord op de diff.

Je krijgt de antwoorden op de threads als tekst. De skill plaatst ze niet en sluit geen threads.

## Goed om te weten

- **Geen onbeheerde modus.** Een reviewcomment is geen goedgekeurd plan. Wel kun je na je akkoord iets anders gaan doen terwijl de agent de punten verwerkt.
- **Opgeloste threads.** De REST-API van GitHub vertelt niet welke threads zijn opgelost. Dat staat alleen in GraphQL, en dat is in cloudsessies van Claude Code niet beschikbaar. De skill zegt het als hij dit niet kon vaststellen.
- **Patronen.** Ziet de skill een opmerking die vaker terugkomt, dan stelt hij voor er een test, analyzerregel of afspraak van te maken. Zo wordt de volgende run beter.

## Vereisten

`gh`, ingelogd, met schrijfrechten op de branch, en een checkout van de repo. Geen MCP-server en geen plaatshouders.
