# Definition of Done

Checklist voor de `ado-`skills en de `gh-`skills ([.github/skills](../.github/skills)). De punten onder [Teamafspraken](#teamafspraken) verschillen per team: daar staan standaardwaarden om mee te beginnen, geen afspraken van een bestaand team. Pas ze aan in de kopie in je eigen repo.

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

### Infra en pipelines
Alleen bij wijzigingen aan Bicep of aan YAML van Azure Pipelines of GitHub Actions.

- [ ] Bij Bicep: `what-if` is gedraaid voor elke omgeving die verandert, en iemand heeft de uitkomst gelezen. De PR noemt wat er verandert en verklaart elke verwijdering en elke onverwachte wijziging. Neem de ruwe uitvoer niet over: er kunnen gevoelige waarden in staan.
- [ ] Inloggen gaat met een managed identity of workload identity federation. Kan dat niet, dan staat het geheim in Key Vault of in een geheime variabele, en nooit in Bicep, parameterbestanden, gewone outputs, YAML of logs.
- [ ] Rechten zijn zo klein mogelijk: een specifieke rol op de resource of resourcegroep, en een service connection of workflow die niet meer mag dan nodig.
- [ ] Er is geen nieuwe publieke toegang, tenzij dat de bedoeling is en de PR zegt waarom.
- [ ] Een deploy naar productie heeft een goedkeuring of check die niet in dezelfde PR is weggehaald.
- [ ] De PR beschrijft het terugvalplan: hoe je teruggaat, en wat niet terug te draaien is, zoals verwijderde data.

### Bugfixes
- [ ] Er is een regressietest die vóór de fix faalde (om de goede reden) en erna slaagt.
- [ ] De fix lost de oorzaak op, niet alleen het symptoom, en blijft binnen de scope.
- [ ] Vergelijkbare plekken en een eventuele backport naar een release-branch zijn gemeld.

### Pull request
- [ ] Doelbranch is de standaardbranch (`master`, of `main` op GitHub); de branch heet `feature/<id>` of `bugfix/<id>`.
- [ ] Er is niet al een andere actieve PR voor dezelfde branch.
- [ ] De PR-titel en het begin van de beschrijving zijn te begrijpen zonder de code te kennen: wat was het probleem, wat verandert er, en wat moet de lezer doen of weten. Technische details staan daaronder.
- [ ] PR-beschrijving noemt het work item (`Related work items: #<id>`), of op GitHub het issue (`Closes #<n>`).
- [ ] Handmatig getest volgens de scenario's van de skill, door de ontwikkelaar (lokaal, vóór de PR; na `/gh-pickup --unattended` op de draft-PR, vóór de merge).
- [ ] PR-pipeline is groen.

## Teamafspraken

### Vóór de merge
- [ ] **Reviewers:** minstens één persoon die de code niet schreef heeft de PR goedgekeurd. Raakt de PR infra, beveiliging of persoonsgegevens, dan kent een van de reviewers dat onderwerp. Een review door AI telt niet mee.
- [ ] **Testdekking:** elk acceptatiecriterium en elke nieuwe foutafhandeling heeft een test. Er is geen minimumpercentage: dat zegt niet of de tests iets controleren.
- [ ] **Bestaande schuld:** oude format- en analyzer-meldingen staan niet in deze PR, maar in een eigen PR. `TreatWarningsAsErrors` staat aan in nieuwe projecten, en in bestaande projecten zodra ze geen warnings meer hebben.
- [ ] **Documentatie:** API-documentatie, README en beheerinstructies kloppen met de wijziging. Wat gebruikers of beheerders merken, staat in de release notes.
- [ ] **Privacy (AVG), bij persoonsgegevens:** alleen gegevens die nodig zijn, met een bekend doel, een bewaartermijn en beperkte toegang. Ze staan niet in logs of testdata. Een nieuw gebruik van persoonsgegevens is besproken met de privacyverantwoordelijke.

### Na de merge, voordat het work item dicht gaat
- [ ] **Testomgeving:** de wijziging staat op de testomgeving en de ontwikkelaar heeft de belangrijkste scenario's daar gecontroleerd.
- [ ] **Acceptatie:** de PO heeft elk acceptatiecriterium op de testomgeving bekeken en afgevinkt.
- [ ] **State van het work item:** wie het oppakt zet het op *Active*. Bij het openen van de PR gaat het naar *On Hold* met de tag `PR`. De ontwikkelaar sluit het na de acceptatie. Op GitHub sluit de merge het issue; heropen het als de acceptatie daarna mislukt.
