# Skill: gh-refine

Verfijnt GitHub-issues en legt, na jouw akkoord, het plan vast op het issue. Dat maakt het mogelijk om het werk daarna zonder toezicht te laten uitvoeren.

```
/gh-refine 12
/gh-refine 12 13
```

## Verschil met ado-refine

[`ado-refine`](../ado-refine/README.md) schrijft niets: je plaatst zelf wat je overneemt. `gh-refine` heeft een tweede fase, die na een expliciet akkoord twee dingen kan doen:

1. het goedgekeurde plan als comment op het issue zetten;
2. het label `ready-for-agent` zetten, als je ook toestemming geeft voor onbeheerde uitvoering.

Daarmee verhuist checkpoint 1 van [`gh-pickup`](../gh-pickup/README.md) naar voren in de tijd. Jij beslist nog steeds over het plan, maar op het moment dat het jou uitkomt en niet midden in de uitvoering.

## Waarom een label als goedkeuring

In een publieke repo kan iedereen een comment plaatsen, dus een tekst als "akkoord" bewijst niets. Een label zetten kan alleen met minstens triagerechten, en GitHub legt vast wie het deed en wanneer. `gh-pickup --unattended` eist dat iemand met schrijfrechten het label zette, en dat het plan daarna niet meer is gewijzigd.

**Beperking:** de agent werkt met jouw GitHub-account. Technisch kan hij het label dus zelf zetten. Dat hij dit alleen na jouw akkoord doet, is een regel in de skill en geen afdwinging. De echte grens is dat er niets op de standaardbranch komt zonder dat jij merget: zet daar branchbescherming op.

## Vereisten

`gh`, ingelogd met rechten om issues te labelen, en een checkout van de repo. Er is geen MCP-server nodig en er zijn geen plaatshouders in te vullen.

## Tips

- De vraag "wat is buiten scope" en de lijst "stop en vraag als" bepalen het meest hoe goed een onbeheerde run verloopt.
- Is het advies *niet geschikt voor onbeheerd werk*, gebruik dan `/gh-pickup <n>` zonder vlag. Dan zit je er zelf bij.
- Zie [`docs/workflow.md`](https://github.com/gvh1993/Ai-tools/blob/main/docs/workflow.md) voor hoe dit in een werkdag past.
