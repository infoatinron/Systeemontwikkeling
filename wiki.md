### Genereren van frontend code

Uit een wireframe gemaakt met draw.io, kan frontend code worden gegenereerd. Het .drawio-bestand kan aan Codex worden aangeleverd, of worden geexporteerd als SVG, PDF of PNG. Codex kan de wireframe omzetten naar frontendcode, bijvoorbeeld in React, Vue of gewone HTML/CSS. Het handigst is het originele .drawio-bestand: daarin kan Codex vaak teksten, vormen en verhoudingen beter uitlezen. Vertel erbij welk framework er gebruikt wordt en of de pagina interactief gemaakt moet worden. Daarop kan Codex de code afstemmen.<br><br>
Een wireframe laat vooral zien hoe het formulier eruitziet; een functionele beschrijving legt uit wat er gebeurt als iemand het gebruikt.

Handige punten om mee te geven zijn bijvoorbeeld:
- Welke velden verplicht zijn en welke invoer geldig is
- Wat er gebeurt bij klikken, selecteren of wijzigen
- Welke foutmeldingen en tussenstappen er zijn
- Wat er gebeurt na verzenden: bevestiging, vervolgscherm of opslaan
- Eventuele uitzonderingen, zoals annuleren of teruggaan
Het hoeft niet uitgebreid of technisch te worden beschreven. Een paar concrete voorbeelden van gebruikersacties en de verwachte uitkomst zijn vaak al genoeg.<br><br>
Het makkelijkst is om het .drawio-bestand aan te leveren met daarnaast een korte functionele beschrijving. Die beschrijving mag gewoon een .md, .txt of Word-bestand zijn; je kunt de tekst ook in je bericht zetten.

Gebruik bijvoorbeeld dit sjabloon:
### Scherm of formulier
Naam:<br>
Doel:

### Velden
- Naam: verplicht, tekst
- E-mailadres: verplicht, geldig e-mailadres
- Opmerking: optioneel

### Gedrag
- Als de gebruiker op Verzenden klikt:
  - Bij ongeldige invoer: toon foutmeldingen bij de betreffende velden
  - Bij geldige invoer: toon een bevestiging en …

### Overige situaties
- Annuleren:
- Teruggaan:
- Laden of fout bij opslaan:

### Techniek
Framework (bijv. React):
Eventuele voorkeuren of beperkingen:<br><br>
Beschrijf vooral wat de gebruiker doet en wat het scherm daarna moet doen. Als iets nog niet vastligt, zet er gerust “nog te bepalen” bij; dan kan Codex aannames markeren en gericht om aanvulling vragen.
