# Definition of Done

Checklist voor de `ado-`skills en de `gh-`skills ([.github/skills](../.github/skills)). De algemene punten staan er al in; wat per team verschilt is `TODO: aanvullen door team`. Voeg afspraken die alleen voor jouw repo gelden toe in de kopie in die repo.

## Algemeen

### Build en tests
- [ ] `dotnet build <solution>.slnx` slaagt zonder errors.
- [ ] Geen nieuwe test-failures ten opzichte van de baseline aan het begin van de branch.
- [ ] Nieuw of gewijzigd gedrag heeft tests, op het niveau en in de testvorm van de repo.
- [ ] `dotnet test <solution>.slnx --filter "Category!=<excluded-category>"` is groen.

### Codekwaliteit
- [ ] De gewijzigde code is gelezen alsof het de eerste keer is: elke naam zegt wat iets doet, en elke methode is duidelijk zonder commentaar. Zo niet, dan is de code eenvoudiger gemaakt, niet uitgelegd met extra commentaar.
- [ ] `dotnet format <solution>.slnx --verify-no-changes --no-restore --include <gewijzigde bestanden>` is schoon.
- [ ] Geen nieuwe analyzer-warnings in gewijzigde code.
- [ ] `.editorconfig` wordt gevolgd.
- [ ] Geen geheimen, connectionstrings of persoonsgegevens in code, tests, commits of PR.
- [ ] Geen wijzigingen buiten de scope van de work items.

### Afhankelijk van de wijziging
- [ ] Wijziging aan entities of `DbContext`: EF Core-migratie aanwezig in het project van die `DbContext`.
- [ ] Nieuwe of gewijzigde route: ook bijgewerkt waar de API nog meer is vastgelegd, zoals een gateway of een OpenAPI-document.

### Bugfixes
- [ ] Er is een regressietest die vóór de fix faalde (om de goede reden) en erna slaagt.
- [ ] De fix lost de oorzaak op, niet alleen het symptoom, en blijft binnen de scope.
- [ ] Vergelijkbare plekken en een eventuele backport naar een release-branch zijn gemeld.

### Pull request
- [ ] Doelbranch is de standaardbranch (`master`, of `main` op GitHub); de branch heet `feature/<id>` of `bugfix/<id>`.
- [ ] Er is niet al een andere actieve PR voor dezelfde branch.
- [ ] PR-beschrijving noemt het work item (`Related work items: #<id>`), of op GitHub het issue (`Closes #<n>`).
- [ ] Handmatig getest volgens de scenario's van de skill, door de ontwikkelaar (lokaal, vóór de PR; na `/gh-pickup --unattended` op de draft-PR, vóór de merge).
- [ ] PR-pipeline is groen.

## TODO: aanvullen door team

- TODO: aanvullen door team: aantal en soort reviewers.
- TODO: aanvullen door team: minimale testdekking.
- TODO: aanvullen door team: omgaan met bestaande format- en analyzer-schuld; wel of niet `TreatWarningsAsErrors`.
- TODO: aanvullen door team: acceptatie door PO en acceptatiecriteria afvinken.
- TODO: aanvullen door team: documentatie (bijvoorbeeld API-documentatie) en release notes.
- TODO: aanvullen door team: deploy naar testomgeving en handmatige test daar.
- TODO: aanvullen door team: security- en privacycheck (AVG) bij wijzigingen aan persoonsgegevens.
- TODO: aanvullen door team: wie zet het work item op welke State, en wanneer.
