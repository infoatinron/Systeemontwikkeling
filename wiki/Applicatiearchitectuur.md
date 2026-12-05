# Applicatiearchitectuur en WebAPI – basistemplate

> **Doel:** gebruik dit document als startpunt voor een nieuwe applicatie. Vul de velden tussen blokhaken in en verwijder keuzes die niet op het project van toepassing zijn.
>
> **Status:** architectuurrichtlijn voor dit project. Dit document maakt onderscheid tussen standaarden, verplichte projectafspraken en keuzes die per systeem moeten worden gemaakt. Het is geen certificering van een implementatie.

## 1. Projectprofiel

| Onderwerp | Projectkeuze |
|---|---|
| Applicatie en doel | [Naam en doel van de applicatie] |
| Eigenaar en contact | [Team / organisatie] |
| Doelgroepen en API-clients | [Gebruikers, systemen, partners] |
| Gegevensclassificatie | [Openbaar / intern / vertrouwelijk / bijzonder] |
| Hosting en omgevingen | [Lokaal, test, acceptatie, productie; hostingplatform] |
| Backendtechnologie | [Bijvoorbeeld ASP.NET Core op .NET 10 LTS of .NET 11 STS] |
| API-stijlen | [REST/HTTP, GraphQL, gRPC, anders; motiveer] |
| Datastores en externe diensten | [Opsomming] |
| Beschikbaarheids- en hersteldoelen | [SLO, RTO, RPO of N.v.t.] |
| Belangrijke wettelijke of contractuele eisen | [Eisen en eigenaar] |

### Versiebeleid voor technologie

Gebruik een ondersteunde runtime en blijf maandelijks beveiligings- en onderhoudsupdates toepassen. Leg vast wie upgrades beoordeelt en hoe snel kritieke updates worden uitgerold. Kies een LTS-versie wanneer een langere ondersteuningsperiode zwaarder weegt dan toegang tot de nieuwste functies. Kies een STS-versie wanneer het team de kortere levenscyclus actief kan bijhouden.

Peildatum van deze template: 3 december 2026. Op die datum zijn .NET 10 LTS en .NET 11 STS ondersteund. Beide krijgen ondersteuning tot november 2028. Gebruik steeds de laatste servicing update en controleer het actuele Microsoft-supportbeleid bij de start van ieder nieuw project.

## 2. Ontwerpprincipes

1. **Duidelijke grenzen:** presentatie, use-cases, domein en infrastructuur hebben afgebakende verantwoordelijkheden.
2. **Afhankelijkheden wijzen naar binnen:** Domein is onafhankelijk van technische details. Application bevat use-cases en de abstraheringen die deze nodig hebben. Infrastructure implementeert die abstraheringen.
3. **Contracten zijn expliciet:** externe clients zien stabiele, gedocumenteerde API-contracten, geen interne entiteiten of databasevormen.
4. **Beveiliging is standaard onderdeel van ontwerp:** vertrouw geen clientinvoer, geef alleen noodzakelijke gegevens vrij en controleer toegang op de juiste resource.
5. **Eenvoud eerst:** voeg patronen, services en bibliotheken alleen toe wanneer ze een concreet probleem oplossen.
6. **Operationeel beheer hoort bij de applicatie:** logging, metrics, tracing, health checks, configuratie en herstelgedrag worden ontworpen en beheerd.

## 3. Logische architectuur

### 3.1 Presentation – WebAPI en andere adapters

**Verantwoordelijkheden**

- Ontvangt externe verzoeken via de gekozen protocollen.
- Valideert protocol- en syntaxisregels, zoals verplichte velden, formaten, maximale invoergrootte en contenttypes.
- Authenticeert de aanroeper en past endpointbeleid toe.
- Zet externe requests om in Application-input en vertaalt use-case-uitkomsten naar protocolresponses.
- Beheert API-request- en responsemodellen, routes, statuscodes, headers en OpenAPI-beschrijvingen.
- Past centrale middleware toe voor foutafhandeling, rate limiting, requestcorrelatie en observability.

**Grenzen**

- Bevat geen bedrijfsregels en spreekt niet rechtstreeks met de database.
- Geeft geen Domain-entiteiten of persistence-modellen rechtstreeks aan clients terug.
- API-modellen zijn eigendom van de presentatie-/contractgrens. Ze zijn geen interne use-case- of domeinmodellen.
- Autorisatie op een object of bedrijfsregel wordt ook in de Application-laag gecontroleerd wanneer die regel daar geldt; een route-attribuut alleen is daarvoor niet voldoende.

ASP.NET Core Controllers en Minimal APIs zijn beide geldige manieren om HTTP-endpoints te bouwen. Kies één hoofdvorm per service, tenzij een gemotiveerde migratie of technische noodzaak een combinatie vereist.

### 3.2 Application – use-cases

**Verantwoordelijkheden**

- Modelleert applicatiebewerkingen als use-cases, bijvoorbeeld een gebruiker registreren of een bestelling plaatsen.
- Orkestreert transacties en roept domeingedrag en benodigde ports aan.
- Definieert use-case-input en -output, applicatiebeleid, en interfaces voor externe capaciteiten die use-cases nodig hebben.
- Voert use-case-validatie en toegangscontroles uit die afhangen van gebruiker, resource of bedrijfscontext.
- Beheert consistentiegrenzen en bepaalt waar transacties beginnen en eindigen.

**Grenzen**

- Is niet afhankelijk van HTTP, ASP.NET Core, database-implementaties of leveranciers-SDK’s.
- Gebruikt abstraheringen voor externe effecten, zoals repositories, berichtenverzending of een betalingsprovider.
- Houdt API-DTO’s buiten de use-case-contracten. Een API-adapter vertaalt tussen beide.
- Bevat geen algemene domeinregels die thuishoren in Domain.

### 3.3 Domain – bedrijfsmodel en regels

**Verantwoordelijkheden**

- Bevat de bedrijfsconcepten, entiteiten, value objects, domeinservices en invarianten die de kern van het probleem vormen.
- Bewaakt dat domeinobjecten nooit in een ongeldige toestand komen.
- Bevat alleen abstraheringen wanneer die werkelijk bij het domein horen.

**Grenzen**

- Is niet afhankelijk van Presentation, Application, Infrastructure, frameworks, databases of netwerkprotocollen.
- Bevat geen transport-, opslag- of frameworkgedrag.
- Houdt regels die alleen voor een specifieke use-case gelden in Application; houd algemene bedrijfsinvarianten in Domain.

### 3.4 Infrastructure – technische implementaties

**Verantwoordelijkheden**

- Implementeert ports die door Application en, waar passend, Domain zijn gedefinieerd.
- Beheert database- en cachetoegang, externe API-clients, bestandsopslag, berichtenverkeer en technische integraties.
- Bevat framework- en leveranciersspecifieke configuratie.
- Registreert implementaties in de composition root via dependency injection.

**Grenzen**

- Is afhankelijk van de abstraheringen naar binnen toe; Application en Domain verwijzen niet terug naar Infrastructure.
- Houdt database-entiteiten en migraties buiten de publieke API-contracten.
- Behandelt timeouts, retries en foutvertaling passend bij de externe afhankelijkheid; herhaalt geen niet-idempotente bewerking zonder veilige strategie.

### 3.5 Afhankelijkheidsregels

**Compile-time-richting**

- Presentation → Application
- Application → Domain
- Infrastructure → ports in Application en/of Domain, plus de benodigde technische bibliotheken
- DatabaseTooling → Infrastructure wanneer de tooling de DbContext of migraties nodig heeft
- Composition root → alle concrete onderdelen om de applicatie te configureren

Api mag Infrastructure alleen kennen om de composition root te configureren. DatabaseTooling is een ontwikkel-/deploymenthulpmiddel en wordt niet gerefereerd door Api, Application of Domain en wordt niet in de runtime-applicatie opgenomen. De runtime-aanroep kan vanuit Application een interface gebruiken waarvan de concrete implementatie in Infrastructure staat. Dat verandert de compile-time-richting niet. Teken runtime- en compile-time-richtingen apart in architectuurdiagrammen wanneer de uitvoering anders kan worden gelezen.

## 4. API-contract en HTTP-afspraken

Deze sectie geldt voor HTTP-API’s. Pas de equivalente contract- en foutafspraken toe op GraphQL- of gRPC-interfaces.

### 4.1 API-contract

- Publiceer een machineleesbaar OpenAPI-document voor HTTP-endpoints en houd het synchroon met de implementatie.
- Gebruik OpenAPI 3.2.1 als doelversie wanneer de gekozen tooling en clients deze ondersteunen. ASP.NET Core 11 genereert standaard OpenAPI 3.2. Als downstream tooling dat nog niet ondersteunt, kies en documenteer expliciet een ondersteunde versie, bijvoorbeeld 3.1.
- Beschrijf per operatie doel, parameters, request- en responsemodellen, autorisatie, mogelijke statuscodes, foutresponses en voorbeelden.
- Behandel wijzigingen als contractwijzigingen. Voeg compatibele velden waar mogelijk toe; verwijder of herinterpreteer bestaande velden niet stilzwijgend.
- Houd een inventaris bij van endpoints en versies, hun eigenaar, dataclassificatie en lifecycle. Kondig uitfasering aan en documenteer een einddatum en migratiepad.
- Schakel interactieve documentatie in productie alleen in wanneer de doelgroep, toegangsbeveiliging en informatie die wordt blootgesteld dit toelaten.

### 4.2 HTTP-semantiek

- Modelleer endpoints rond resources en gebruik HTTP-methodes volgens hun standaardbetekenis. Gebruik GET voor lezen; wijzig servertoestand niet als neveneffect van GET.
- Gebruik statuscodes die de uitkomst correct beschrijven. Documenteer relevante succes-, validatie-, authenticatie-, autorisatie-, conflict- en serverfouten.
- Gebruik request- en responsecontenttypes expliciet en documenteer ze. Stuur geen onnodige gegevens terug.
- Gebruik caching en validators alleen wanneer de resource en autorisatiecontext dat veilig toelaten. Stel passende cacheheaders in voor gevoelige responses.
- Maak paginering, sortering en filtering expliciet; begrens hoeveel werk en data één request kan veroorzaken.
- Definieer idempotentie voor mutaties waar retries of netwerkherhaling mogelijk zijn. Gebruik idempotency keys of een andere gedocumenteerde methode waar dubbele verwerking schade kan veroorzaken.
- Gebruik conditionele updates of concurrency control wanneer gelijktijdige wijzigingen verlies van gegevens kunnen veroorzaken.
- Kies een versiebeleid dat past bij clients en lifecycle. URL-versies zijn een mogelijke projectkeuze, geen algemene HTTP-verplichting.

### 4.3 Foutcontract

- Gebruik voor HTTP-problemen een consistente response op basis van RFC 9457, Problem Details.
- Koppel fouttypes aan stabiele identificatie, HTTP-status en veilige, bruikbare toelichting.
- Geef geen stacktraces, geheimen, SQL-details, interne hostnamen of persoonsgegevens vrij.
- Gebruik validatiefouten op een consistente manier zodat clients veldfouten machinaal kunnen verwerken.
- Log de technische oorzaak intern met correlatie-ID; laat die details niet onbedoeld in de response belanden.

## 5. Beveiliging en privacy

Beoordeel beveiliging per dreigingsmodel en gegevensclassificatie. Leg uitzonderingen en compenserende maatregelen vast.

### 5.1 Identiteit en toegangscontrole

- Scheid authenticatie (wie is de aanroeper?) van autorisatie (wat mag die aanroeper doen?).
- Gebruik een passende, ondersteunde identity provider en een gedocumenteerd protocol. Bij OAuth 2.0: volg de actuele OAuth Security Best Current Practice, RFC 9700, en gebruik geen verouderde of onveilige flows.
- Vereis authenticatie standaard voor niet-publieke endpoints. Markeer openbare endpoints expliciet.
- Pas least privilege toe op gebruikers, services, scopes, rollen en databaseaccounts.
- Controleer autorisatie op objectniveau voor ieder object dat op basis van een client-ID wordt opgehaald of gewijzigd. Controleer ook autorisatie van gevoelige eigenschappen en functies.
- Gebruik geen API-sleutels als vervanging voor gebruikersauthenticatie en fijnmazige autorisatie wanneer die nodig zijn.
- Bewaar secrets in een geschikte secret store; commit ze niet in broncode of configuratiebestanden.

### 5.2 Verkeer en invoer

- Gebruik TLS voor netwerkverkeer en veilige headers/configuratie volgens de hostingomgeving.
- Beperk CORS tot expliciet goedgekeurde origins en benodigde methodes/headers. CORS is geen autorisatiemechanisme.
- Valideer syntaxis, bereik, lengte en toegestane waarden aan de rand. Vertrouw daarnaast op Domain-invarianten voor bedrijfsregels.
- Gebruik allowlists voor bindbare velden en responseprojecties om mass assignment en onbedoelde gegevensblootstelling te voorkomen.
- Beperk requestgrootte, uitvoeringstijd, gelijktijdigheid en aantallen verzoeken passend bij het risico en de capaciteit. Geef bij throttling een passende response terug.
- Bescherm tegen SSRF wanneer de applicatie door clients aangeleverde URL’s of netwerkbestemmingen ophaalt.
- Beperk toegang tot gevoelige bedrijfsstromen met passende quotas, antifraudebeleid of aanvullende verificatie.

### 5.3 Privacy en logging

- Verzamel en bewaar alleen persoonsgegevens die nodig zijn voor het doel.
- Leg bewaartermijnen, verwijdering, toegangsbeheer en eventuele auditvereisten vast.
- Log geen wachtwoorden, tokens, secrets of volledige gevoelige payloads.
- Beperk toegang tot logs en tracegegevens en stel bewaartermijnen vast.
- Behandel privacyrechten en privacy-by-design volgens de toepasselijke wet- en regelgeving; leg de verantwoordelijke rol vast.

## 6. Validatie, transacties en betrouwbaarheid

- Pas snelle invoer- en protocolvalidatie toe in Presentation; pas use-casevalidatie toe in Application; bewaak onveranderlijke bedrijfsregels in Domain.
- Gebruik een consistente transactiestrategie per use-case. Maak transacties niet groter dan nodig.
- Stel timeouts in voor externe aanroepen. Voeg retries alleen toe voor tijdelijke fouten en alleen wanneer de operatie veilig herhaalbaar is.
- Gebruik circuit breaking, bulkheads of queues wanneer de afhankelijkheden en beschikbaarheidsdoelen dit rechtvaardigen.
- Behandel gedeeltelijk falen expliciet. Documenteer compensatie, herverwerking en dead-letter-afhandeling waar berichten of meerdere systemen betrokken zijn.
- Maak health checks onderscheidend: liveness controleert of het proces draait; readiness bepaalt of het verkeer kan aannemen. Laat health endpoints geen gevoelige configuratie tonen.
- Definieer maximale payloads, databasequerylimieten en resourcegebruik zodat een request geen onbeheersbare belasting kan veroorzaken.

## 7. Observability en beheer

- Gebruik gestructureerde logs met tijdstempel, niveau, service/versie en trace- of correlatie-ID.
- Meet relevante technische en functionele metrics, waaronder foutpercentage, latency, throughput en afhankelijkheidsfouten.
- Gebruik distributed tracing voor verzoeken die meerdere services of externe afhankelijkheden raken.
- Stel dashboards en alerts in op basis van service-doelen; wijs een eigenaar toe voor opvolging.
- Beheer configuratie per omgeving en valideer verplichte configuratie bij startup.
- Leg deployment-, rollback-, database-migratie- en incidentprocedures vast.
- Maak diagnostische endpoints alleen beschikbaar volgens een expliciet toegangsbeleid.

## 8. Datatoegang en integraties

- Definieer eigenaarschap en lifecycle van gegevens, inclusief schemawijzigingen en migraties.
- Plaats de DbContext, providerconfiguratie en EF Core-migraties in Infrastructure, tenzij bewust een apart migratieproject is gekozen. Migraties en SQL-scriptgeneratie zijn providerafhankelijk; behandel SQL Server- en PostgreSQL-migraties daarom als aparte, providergerichte workflows wanneer beide worden ondersteund. Gebruik DatabaseTooling voor eigen herhaalbare ontwikkel- of deploytaken; houd die code buiten de runtime-afhankelijkheden.
- Gebruik voor design-time aanmaak van de DbContext zo nodig IDesignTimeDbContextFactory. Configureer dezelfde provider en modelinstellingen als tijdens runtime en gebruik geen productiegeheimen in toolingconfiguratie.
- Genereer voor gecontroleerde deployments een migratiebundle of SQL-script. Beoordeel gegenereerde scripts op dataverlies en providercompatibiliteit voordat ze worden toegepast. Gebruik een aparte deploymentidentiteit met schemarechten; geef de runtime-identiteit normaal gesproken geen rechten om het schema te wijzigen.
- Gebruik repositories of andere ports wanneer die een nuttige grens vormen tussen use-case/domein en opslag. Introduceer geen generieke repositorylaag zonder concrete reden.
- Houd transacties en query-optimalisaties dicht bij de opslagimplementatie, maar laat bedrijfsinvarianten niet uitsluitend van databaseconstraints afhangen.
- Gebruik een outbox/inbox of vergelijkbaar patroon wanneer betrouwbaarheid tussen database en berichtenbus vereist is.
- Beheer externe contracten, timeouts, throttling, foutvertaling, credentials en versie-upgrades per integratie.
- Behandel externe responses als onbetrouwbare invoer en valideer ze voordat ze de applicatie beïnvloeden.

## 9. Test- en kwaliteitsstrategie

Leg voor het project vast hoe de volgende eigenschappen worden gecontroleerd:

- **Unit-tests:** domeinregels en use-casegedrag zonder echte infrastructuur.
- **Integratietests:** database, authenticatie, serialisatie, middleware en externe adapters met passende testvoorzieningen.
- **Contractcontroles:** OpenAPI-validatie, compatibiliteitscontrole en waar nodig consumer/provider-contracten.
- **Beveiligingscontroles:** autorisatie op functie-, object- en eigenschapsniveau; invoergrenzen; throttling; configuratie en dependency scanning.
- **End-to-end-controles:** kritieke gebruikers- en bedrijfsstromen in een representatieve omgeving.
- **Kwaliteitsgates:** formattering, statische analyse, kwetsbare afhankelijkheden en buildstatus.

Bepaal per categorie de eigenaar, uitvoerfrequentie en releaseblokkade. Een teststrategie in dit document vervangt geen tests in de implementatie.

## 10. Architectuurkeuzes en optionele patronen

Vul per keuze de reden, eigenaar en herzieningsdatum in.

| Keuze | Besluit / reden |
|---|---|
| REST, GraphQL, gRPC of combinatie | [Kies op basis van clientbehoefte, contracten, streaming en teamervaring] |
| Controllers of Minimal APIs | [Keuze; consistentie en reden] |
| CQRS | [Alleen toepassen waar read- en write-modellen wezenlijk verschillen] |
| Mediatorbibliotheek | [Optioneel; library-onafhankelijk houden van de architectuur] |
| Repository/unit of work | [Alleen waar het een zinvolle abstractie of testgrens geeft] |
| Database(s) en cache | [Keuze en reden] |
| Sync of async integratie | [Keuze en fout-/herstelstrategie] |
| API-versiebeleid | [Compatibiliteits- en uitfaseringsbeleid] |
| OpenAPI-versie en tooling | [Versie plus compatibiliteit met clients/generators] |
| Authenticatieprovider en tokenbeleid | [Keuze en beheerder] |
| Deploymentvorm | [Keuze, schaal- en herstelstrategie] |

CQRS, MediatR, event sourcing, microservices, repositories, Kubernetes en een specifieke cloudprovider zijn geen vereisten van Clean Architecture of WebAPI-standaarden. Voeg ze alleen toe met een concrete reden en benoem de operationele kosten.

## 11. Referentie-indeling van projecten

Een mogelijke oplossingstructuur:

- **Product.Api** – HTTP-endpoints, API-modellen, OpenAPI, middleware en composition root.
- **Product.Application** – use-cases, input/output-modellen, poorten en applicatiebeleid.
- **Product.Domain** – bedrijfsmodel, invarianten en domeinservices.
- **Product.Infrastructure** – database, externe services en adapters.
- **tools/Product.DatabaseTooling** – class library die het solutiontemplate aanmaakt voor eigen EF Core-scaffolding, migratie- of SQL-scriptworkflow. Behoud en vul hem wanneer de applicatie die eigen tooling nodig heeft; verwijder hem wanneer niet. Hij mag naar Infrastructure verwijzen, maar niet andersom. Als de tooling zelfstandig moet worden uitgevoerd, kan een console-app de class library aanroepen.
- **Product.Contracts** – alleen wanneer externe contracten bewust los van de API-host worden beheerd.
- **Product.Tests.Unit / Integration / Contract** – tests per afgesproken kwaliteitsstrategie.

Pas de indeling aan wanneer de oplossing klein is. DatabaseTooling is een ontwikkel-/deploymenthulpmiddel, geen extra applicatielaag en geen onderdeel van de productiehost. Het aantal projecten op zichzelf garandeert geen goede architectuur.

## 12. Besluit- en uitzonderingenregister

| Datum | Onderwerp | Besluit of afwijking | Reden / risico | Eigenaar | Herzien op |
|---|---|---|---|---|---|
| [datum] | [onderwerp] | [besluit] | [reden en maatregelen] | [team/rol] | [datum] |

## 13. Bronnen en peildatum

De onderstaande primaire bronnen zijn gebruikt om de protocol-, documentatie-, beveiligings-, database- en platformverwijzingen in deze template te controleren. Controleer ze opnieuw bij projectstart en periodieke architectuurreviews, omdat standaarden, runtimes en ondersteuning wijzigen.

- HTTP Semantics, RFC 9110: https://www.rfc-editor.org/rfc/rfc9110.html
- Problem Details for HTTP APIs, RFC 9457: https://www.rfc-editor.org/rfc/rfc9457.html
- OpenAPI Specification 3.2.1: https://spec.openapis.org/oas/v3.2
- ASP.NET Core OpenAPI: https://learn.microsoft.com/en-us/aspnet/core/fundamentals/openapi
- ASP.NET Core Web APIs: https://learn.microsoft.com/en-us/aspnet/core/web-api/
- ASP.NET Core authorization: https://learn.microsoft.com/en-us/aspnet/core/security/authorization/introduction
- ASP.NET Core rate limiting: https://learn.microsoft.com/en-us/aspnet/core/performance/rate-limit
- EF Core design-time DbContext creation: https://learn.microsoft.com/en-us/ef/core/cli/dbcontext-creation
- EF Core migrations and deployment: https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/applying
- EF Core CLI tools: https://learn.microsoft.com/en-us/ef/core/cli/dotnet
- OAuth 2.0 Security Best Current Practice, RFC 9700: https://www.rfc-editor.org/rfc/rfc9700.html
- OWASP API Security Top 10: https://api-security.owasp.org/editions/2023/en/0x11-t10/
- .NET releases and support: https://learn.microsoft.com/en-us/dotnet/core/releases-and-support



