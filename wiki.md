Hieronder staat een wiki-klare versie. Een afbeelding is niet nodig; de Mermaid-flowchart geeft de werkwijze compact weer.

```markdown
# Werkwijze: van idee naar frontend

Deze werkwijze houdt de functionele wensen, het ontwerp, de backend en de frontend op elkaar afgestemd. De backend wordt gemaakt in Visual Studio. Voor de frontend gebruiken we VS Code en sluiten we aan op de bestaande WebAPI.

## Overzicht

```mermaid
flowchart TD
    A[Use cases uitwerken in draw.io] --> B[User stories en acceptatiecriteria opstellen]
    B --> C[Wireframes en formuliergedrag beschrijven]
    C --> D[Backend en WebAPI maken in Visual Studio]
    D --> E[API-contract vastleggen met OpenAPI / Swagger]
    E --> F[Project en documentatie opnemen in GitHub]
    F --> G[Frontend maken in VS Code]
    G --> H[Frontend aansluiten op de WebAPI]
    H --> I[Controleren aan de hand van de acceptatiecriteria]
```

## 1. Use cases uitwerken

Beschrijf in draw.io welke doelen gebruikers met het systeem willen bereiken en welke stappen daarbij horen. Een use case maakt duidelijk wie het systeem gebruikt en wat diegene ermee wil doen.

## 2. User stories afleiden

Leid uit de use cases concrete user stories af. Leg per story vast wat de gebruiker wil bereiken en wanneer de functionaliteit goed werkt.

Gebruik bijvoorbeeld dit format:

> Als **[type gebruiker]** wil ik **[actie of doel]**, zodat **[reden of resultaat]**.

Voeg acceptatiecriteria toe. Beschrijf daarin welk gedrag zichtbaar moet zijn, waaronder eventuele validatie, foutmeldingen en bevestigingen. Verwijs waar mogelijk naar de bijbehorende use case.

## 3. Wireframes en formuliergedrag beschrijven

Maak de schermen en formulieren in draw.io. Een wireframe laat zien hoe een scherm is ingedeeld. Beschrijf daarnaast per formulier wat er gebeurt wanneer de gebruiker velden invult, acties uitvoert of het formulier verzendt.

Leg bijvoorbeeld vast:

- Welke velden verplicht zijn en welke invoer geldig is
- Welke foutmeldingen verschijnen bij ongeldige invoer
- Wat er gebeurt bij verzenden, annuleren of teruggaan
- Welke bevestiging of vervolgstap volgt na een geslaagde actie

## 4. Backend en API bouwen

Bouw de backend en controllers als WebAPI in Visual Studio. Leg per frontendactie vast welke API-route nodig is, met de HTTP-methode, invoer en verwachte respons.

Documenteer het API-contract bij voorkeur met OpenAPI/Swagger. Dat contract beschrijft hoe de frontend en backend met elkaar communiceren.

## 5. Documentatie en code opnemen in GitHub

Bewaar de code en bijbehorende ontwerpdocumenten in GitHub. Een mogelijke indeling is:

```text
docs/
  use-cases.drawio
  wireframes.drawio
  user-stories.md
  api.yaml
backend/
frontend/
```

De exacte indeling kan per project verschillen. Het belangrijkste is dat de documentatie terug te vinden is en aansluit op de code.

## 6. Frontend maken en aansluiten

Wanneer de backend en het API-contract beschikbaar zijn, open je het project in VS Code en bouw je de frontend op basis van de wireframes en stories. Laat de frontend de bestaande WebAPI gebruiken en volg het API-contract voor requests en responses.

## 7. Controleren aan de hand van de stories

Loop de acceptatiecriteria per story na. Controleer of de schermen, formulieracties, validatie en API-koppeling overeenkomen met wat is afgesproken. Werk documentatie en code bij wanneer de afspraken veranderen.

## Checklist voor de start van frontendwerk

- [ ] De relevante use cases zijn uitgewerkt
- [ ] De user stories en acceptatiecriteria zijn beschikbaar
- [ ] De wireframes zijn beschikbaar
- [ ] Het formuliergedrag is beschreven
- [ ] De API-routes en request-/responseformaten zijn bekend
- [ ] Het backendproject en de documentatie zijn beschikbaar in GitHub
```
