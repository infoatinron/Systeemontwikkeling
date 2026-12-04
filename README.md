# Systeemontwikkeling
### Agile way of working
We werken volgens een agile aanpak die de betrokken stakeholders betrekt bij het design proces.<br>
Bij het ontwikkelproces maken we gebruik van artificial intelligence toepassingen zoals Codex.
<!--- hoe werk wordt gepland en opgepakt;
- hoe branches, commits en pull requests worden gebruikt;
- welke reviews en automatische controles nodig zijn;
- hoe wijzigingen worden samengevoegd, uitgebracht en uitgerold;
- hoe je terugdraait als een release problemen veroorzaakt.-->

### Werken onder architectuur
We werken onder architectuur hetgeen betekent dat de ontwikkeling wordt gestuurd door vooraf vastgestelde architectuurprincipes, richtlijnen en ontwerpkeuzes. De software wordt dus niet alleen gebouwd om de gewenste functionaliteit te leveren, maar ook om te passen binnen een bredere visie op structuur, kwaliteit en samenhang.<br>

De architectuur bepaalt hoe de software wordt opgebouwd. We nemen beslissingen binnen afgesproken kaders.<br>
Aspecten zoals onderhoudbaarheid, schaalbaarheid, beveiliging, prestaties en integratie worden vooraf meegenomen.
Nieuwe onderdelen moeten passen binnen de bestaande architectuur en niet als losse oplossingen worden toegevoegd (schaalbaarheid).<br><br>
Essentieel is om in alle opzichten transparant te zijn en vooral te werken vanuit de filosofie van eenvoud (kiss).

### Applicatiearchitectuur
* Toepassing van clean architecture.
* Backend en frontend templates om snel en efficiënt het raamwerk van een applicatie op te zetten.
* Open source producten waarbij streng gelet wordt op de algehele maturity van componenten.
* Beproefde open source databases zoals bij voorkeur PostgreSQL. 

### API’s
Een API (Application Programming Interface) is een afgesproken manier waarop softwaretoepassingen met elkaar kunnen communiceren en gegevens of functies kunnen uitwisselen. Een API vormt de brug tussen twee systemen, zodat ze diensten of gegevens van elkaar kunnen gebruiken zonder te weten hoe de interne werking eruitziet.<br><br>
Waar applicaties via HTTP met elkaar communiceren, gebruiken we waar passend een WebAPI.

### Testen
Applicatie testen we zowel functioneel (FAT, GAT) als technisch (unit testen, systeemtesten). AI kan hierbij een nuttige hulp zijn.

### Beveiliging
Veilige softwareontwikkeling vereist beveiligde communicatie (TLS/HTTPS), sterke authenticatie en autorisatie (OAuth, MFA), veilige opslag van gegevens (encryptie), naleving van OWASP-richtlijnen en continu onderhoud via patches, scans en monitoring. Dit verkleint de kans op datalekken, misbruik en cyberaanvallen.

### Deployment
De huidige best practice is automatische deployment via een CI/CD-pipeline, bij voorkeur met containers (Docker) en orkestratie via Kubernetes. Azure DevOps, GitHub Actions, GitLab CI/CD en Jenkins behoren tot de meest gebruikte deploymentplatformen.<br>Open source platformen zoals ForgeJo sluiten aan op de behoefte naar meer digitale autonomie.

