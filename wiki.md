# Werkwijze: van use case naar frontend

Deze werkwijze beschrijft hoe we van een idee en ontwerp naar een frontend komen die aansluit op een zelfgebouwde WebAPI. De use cases, stories, wireframes, API-afspraken en code worden bij het project in GitHub bijgehouden.

## Rollen en werkwijze

- **Jij** werkt de use cases en stories uit en bouwt de backend als WebAPI in Visual Studio.
- **Codex** kan helpen de stories en API-afspraken aan te scherpen en frontendcode te maken op basis van de documentatie en wireframes.
- **VS Code** gebruik je wanneer we aan de frontend werken en die op de backend laten aansluiten.

De frontend kan bijvoorbeeld in React, Vue of gewone HTML/CSS worden gemaakt. Kies het framework en eventuele technische voorkeuren voordat de frontend wordt uitgewerkt.

## Proces in het kort
```
1. Use cases uitwerken in draw.io
2. User stories afleiden
3. Acceptatiecriteria enformuliergedrag beschrijven
4. Wireframes maken in draw.io
5. Backend en WebAPI bouwen inVisual Studio
6. API-contract vastleggen metOpenAPI / Swagger
7. Project en documentatieopnemen in GitHub
8. Frontend maken in VS Code
9. Frontend aansluiten op deWebAPI
10.Resultaat nalopen aan de handvan de stories
```
## 1. Use cases maken

Maak in draw.io een overzicht van de doelen die gebruikers met het systeem willen bereiken en de stappen die ze daarvoor doorlopen. Use cases helpen om de gewenste functionaliteit af te bakenen.

Bewaar het originele `.drawio`-bestand in GitHub. Dat formaat is handig om het diagram later te bewerken. Een export als SVG, PDF of PNG kan aanvullend zijn.

Gebruik het draw.io-diagram voor het overzicht en zet de beschrijvingen in een apart Markdown-bestand, bijvoorbeeld docs/use-cases.md. Geef elke use case een vaste ID, zoals UC-01, en gebruik diezelfde ID in het diagram. Zo kan ik de diagrammen en beschrijvingen makkelijk aan elkaar koppelen.

Je kunt dit sjabloon per use case kopiëren:

```
## UC-01 — Aanvraag indienen

**Doel:** Wat wil de gebruiker bereiken?  
**Primaire actor:** Wie start de use case?  
**Voorwaarden vooraf:** Wat moet al waar zijn?  
**Startgebeurtenis:** Waardoor begint de use case?

### Hoofdstroom
1. De gebruiker opent het aanvraagformulier.
2. De gebruiker vult de gegevens in.
3. De gebruiker verzendt de aanvraag.
4. Het systeem slaat de aanvraag op en toont een bevestiging.

### Alternatieve of foutstromen
- **3a.** Verplichte gegevens ontbreken: het systeem toont een melding bij de betreffende velden.
- **3b.** Opslaan mislukt: het systeem toont een foutmelding en laat de invoer staan.

**Resultaat achteraf:** Wat is er veranderd of bereikt?  
**Regels of opmerkingen:** Eventuele aanvullende voorwaarden.
```
## 2. User stories en acceptatiecriteria opstellen

Leid de stories af uit de use cases. Verwijs waar mogelijk naar de bijbehorende use case, zodat duidelijk blijft waar een story vandaan komt.

Gebruik bijvoorbeeld:

> Als **[type gebruiker]** wil ik **[actie of doel]**, zodat **[reden of resultaat]**.

Beschrijf bij elke story acceptatiecriteria: concrete voorwaarden waaraan te zien is dat de functionaliteit werkt. Denk aan de acties die de gebruiker uitvoert en de uitkomst die daarna zichtbaar moet zijn.

## 3. Wireframes en gedrag beschrijven

Maak in draw.io wireframes van de schermen en formulieren. Een wireframe laat de indeling en zichtbare onderdelen zien. Beschrijf daarnaast het gedrag: wat gebeurt er als de gebruiker invoer wijzigt, een knop kiest of een formulier verzendt?

Leg bijvoorbeeld vast:

- Welke velden verplicht zijn en welke invoer geldig is
- Welke validatie en foutmeldingen nodig zijn
- Wat er gebeurt bij verzenden, annuleren of teruggaan
- Welke bevestiging of vervolgstap volgt na een geslaagde actie
- Of er laad-, lege of fouttoestanden zijn

Het `.drawio`-bestand geeft de visuele structuur; de functionele beschrijving legt de werking uit.

## 4. Backend en API bouwen

Bouw de backend en controllers als WebAPI in Visual Studio. De frontend heeft duidelijke afspraken nodig om de API te kunnen gebruiken.

Leg per relevante actie vast:

- De route, bijvoorbeeld `POST /api/aanvragen`
- De HTTP-methode
- De requestvelden en hun betekenis
- De verwachte response bij succes
- De validatiefouten en andere foutresponses
- De authenticatie, als die van toepassing is

Leg deze afspraken bij voorkeur vast als OpenAPI/Swagger-document (`openapi.yaml` of `openapi.json`). Als de API nog niet bestaat, kunnen we het contract eerst samen bepalen, zodat backend en frontend erop aansluiten.

## 5. Documentatie en code in GitHub bewaren

Zet de documentatie en code bij het project in GitHub. Eén mogelijke indeling is:

```text
docs/
  use-cases.drawio
  wireframes.drawio
  user-stories.md
  openapi.yaml
backend/
frontend/
```

De precieze indeling kan per project verschillen. Zorg vooral dat de documenten makkelijk te vinden zijn en bij de actuele code horen. Backend en frontend kunnen in dezelfde repository of in aparte repositories staan. Eén repository is vaak overzichtelijk voor een eerste project.

## 6. Frontend maken en koppelen

Wanneer de backend en het API-contract beschikbaar zijn, gebruiken we de wireframes, stories en API-documentatie om de frontend te maken. Open het project daarvoor in VS Code. De frontend gebruikt de bestaande API en volgt de afgesproken request- en responseformaten.

## 7. Controleren en documentatie bijwerken

Loop de frontend na aan de hand van de acceptatiecriteria. Controleer of de schermen, formulierwerking, validatie en API-koppeling overeenkomen met de afspraken. Werk de stories, wireframes of API-documentatie bij als de functionaliteit verandert.

## Startchecklist voor frontendwerk

- [ ] De use cases zijn uitgewerkt in draw.io
- [ ] De user stories verwijzen waar mogelijk naar de use cases
- [ ] De acceptatiecriteria beschrijven het verwachte gedrag
- [ ] De wireframes zijn beschikbaar
- [ ] Het gedrag van formulieren is beschreven
- [ ] Het API-contract of de Swagger-documentatie is beschikbaar
- [ ] Het project en de documentatie zijn toegankelijk in GitHub
- [ ] Het gewenste frontendframework is bekend

# Full-stack development

Een full-stack ontwikkelaar kan zowel de frontend (wat de gebruiker ziet) als de backend (de logica en data achter de schermen) ontwikkelen en onderhouden.

## Frontend-kennis

Een full-stack ontwikkelaar moet kunnen werken met:

HTML, CSS en JavaScript
Moderne frameworks zoals React, Angular of Vue.js
Responsive design voor desktop, tablet en mobiel
Gebruiksvriendelijkheid (UX) en toegankelijkheid (accessibility)

## Backend-kennis

Daarnaast moet hij of zij kennis hebben van:

Programmeertalen zoals C#, Java, Python, JavaScript (Node.js) of PHP
API-ontwikkeling (REST en eventueel GraphQL)
Authenticatie en autorisatie
Businesslogica en server-side architectuur

## Databases

Een full-stack ontwikkelaar moet kunnen werken met:

Relationele databases zoals SQL Server, PostgreSQL of MySQL
NoSQL-databases zoals MongoDB
Datamodellering en query-optimalisatie
## DevOps en deployment

Steeds vaker behoort ook het volgende tot het takenpakket:

Git en versiebeheer
CI/CD-pipelines (bijvoorbeeld GitHub Actions, Azure DevOps of GitLab CI/CD)
Docker en containertechnologie
Cloudplatformen zoals Azure, AWS of Google Cloud
## Security

Een goede full-stack ontwikkelaar begrijpt:

OWASP Top 10-risico's
Beveiligde authenticatie (OAuth2, OpenID Connect)
Encryptie en veilig omgaan met gegevens
Secure coding-principes
## Architectuur en ontwerp

Omdat je eerder geïnteresseerd was in softwareontwikkeling onder architectuur, is dit ook belangrijk:

Design patterns
Domain-Driven Design (DDD)
SOLID-principes
Microservices en/of modulaire architecturen
UML- en architectuurmodellen
## Soft skills

Naast techniek zijn deze vaardigheden waardevol:

Requirements analyseren
Communiceren met gebruikers en stakeholders
Probleemoplossend denken
Testen en code reviews uitvoeren
## Praktisch profiel

Een moderne full-stack ontwikkelaar kan bijvoorbeeld:

Een webinterface bouwen in React.
Een REST API ontwikkelen in .NET of Node.js.
Gegevens opslaan in SQL Server of PostgreSQL.
Een CI/CD-pipeline in GitHub opzetten.
De applicatie uitrollen in Azure.
De beveiliging, logging en monitoring verzorgen.

Kort gezegd: een full-stack ontwikkelaar overziet de hele keten van gebruikersinterface tot database, deployment en beveiliging, en kan daardoor relatief zelfstandig complete applicaties ontwikkelen en onderhouden. Vanuit architectuurperspectief is het vaak een combinatie van ontwikkelaar, technisch ontwerper en in beperkte mate DevOps-engineer.
