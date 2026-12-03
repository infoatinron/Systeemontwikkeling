## 1. Welke hulp kan Codex bieden bij functioneel testen?

Codex kan helpen om testwerk voor te bereiden, uit te voeren en vast te leggen:

- **Testscenario’s en testgevallen opstellen** op basis van requirements, acceptatiecriteria en procesbeschrijvingen. Het kan ook onduidelijkheden en ontbrekende scenario’s signaleren.
- **De applicatie verkennen en gebruikersstromen doorlopen**, zoals inloggen, een formulier invullen of een bestelling plaatsen. Afhankelijk van de beschikbare browser- en computerfuncties kan Codex daarbij de interface bedienen. ([Computer use](https://developers.openai.com/api/docs/guides/tools-computer-use), [browser in de Codex-desktopapp](https://help.openai.com/en/articles/20001277-using-the-built-in-browser-in-the-chatgpt-desktop-app))
- **Geautomatiseerde tests maken of aanpassen**, bijvoorbeeld end-to-endtests voor belangrijke gebruikersstromen, en helpen bestaande tests uitvoeren en foutmeldingen onderzoeken. Codex kan code inspecteren, schrijven, reviewen en debuggen. ([Code generation](https://developers.openai.com/api/docs/guides/code-generation))
- **Bevindingen rapporteren** met stappen om een fout te reproduceren, het verwachte en waargenomen resultaat en eventuele screenshots of testuitvoer.

Codex kan zo het testwerk versnellen, maar heeft een duidelijke beschrijving nodig van wat de applicatie *hoort* te doen. Zonder verwachte uitkomsten kan hij gedrag waarnemen, maar niet betrouwbaar bepalen of dat gedrag correct is.

## 2. Welke testbasis heeft hij nodig?

De belangrijkste testbasis is een **betrouwbare beschrijving van het gewenste gedrag**. Geef Codex bij voorkeur:

1. **Requirements en acceptatiecriteria** — wat moet de gebruiker kunnen doen en wanneer is een functie geslaagd?
2. **Proces- en scherminformatie** — stappen in de gebruikersstroom, relevante rollen en schermen.
3. **Bedrijfsregels en uitzonderingen** — validaties, grensgevallen, foutafhandeling en autorisaties.
4. **Verwachte uitkomsten** — bijvoorbeeld welke status, melding of gegevenswijziging na een actie hoort te ontstaan.
5. **Testgegevens en accounts** — inclusief de rollen en situaties die nodig zijn om de scenario’s uit te voeren.
6. **Een bereikbare testomgeving** — plus eventuele configuratie, koppelingen of beperkingen die van invloed zijn op de test.
7. **De applicatiecode en bestaande tests**, als Codex ook tests moet automatiseren of technische oorzaken moet onderzoeken.

Een praktisch begin is één afgebakende gebruikersstroom met acceptatiecriteria, testdata en verwachte uitkomsten. Codex kan daar testgevallen van maken, ontbrekende informatie teruggeven en — als de omgeving en benodigde toegang beschikbaar zijn — de stroom testen.