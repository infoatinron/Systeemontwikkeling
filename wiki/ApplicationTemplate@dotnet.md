## Run
<#
-ProjectName = de naam die je aan het dotnet project geeft
-OutputPath = de locatie waar het komt te staan
#>
.\ApplicationTemplate@dotnet.ps1 -ProjectName InfineaPlannerApp -OutputPath D:\Repos\InfineaPlannerApp

## Templatecode
<#
.SYNOPSIS
    Maakt een nieuwe .NET WebAPI-solution met expliciete Clean Architecture-projectgrenzen.

.DESCRIPTION
    Genereert een solution met Api, Application, Domain, Infrastructure, DatabaseTooling
    en testprojecten voor unit-, integratie- en architectuurcontroles.
    DatabaseTooling is bedoeld voor ontwikkel- en migratiewerk en is geen runtime-afhankelijkheid.
    -OutputPath is de exacte solutionmap; zonder deze parameter wordt een map met ProjectName
    onder de huidige werkmap gebruikt.
    De API gebruikt standaard ASP.NET Core Controllers. Kies bewust .NET 10 LTS
    of .NET 11 STS en geef bij een databaseprovider de passende EF Core-versie op.

.EXAMPLE
    .\ApplicationTemplate@dotnet.ps1 -ProjectName KlantPortaal -OutputPath D:\Repos\KlantPortaal

.EXAMPLE
    .\ApplicationTemplate@dotnet.ps1 -ProjectName KlantPortaal -OutputPath D:\Repos\KlantPortaal -TargetFramework net10.0 -DatabaseProvider SqlServer -EfCoreVersion 10.0.4

.EXAMPLE
    .\ApplicationTemplate@dotnet.ps1 -ProjectName KlantPortaal -OutputPath D:\Repos\KlantPortaal -TargetFramework net10.0 -DatabaseProvider PostgreSQL -EfCoreVersion 10.0.4
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z][A-Za-z0-9-]*$')]
    [string]$ProjectName,

    [Parameter()]
    [string]$OutputPath,

    [Parameter()]
    [ValidateSet('net10.0', 'net11.0')]
    [string]$TargetFramework = 'net10.0',

    [Parameter()]
    [ValidateSet('None', 'SqlServer', 'PostgreSQL')]
    [string]$DatabaseProvider = 'None',

    [Parameter()]
    [string]$EfCoreVersion
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-DotNet {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    Write-Host ('dotnet ' + ($Arguments -join ' '))
    & dotnet @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet-opdracht is mislukt (exitcode $LASTEXITCODE): dotnet $($Arguments -join ' ')"
    }
}

function New-DocumentedDirectory {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$Content
    )

    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $Path '.inhoud') -Value $Content.Trim() -Encoding utf8
}

# Valideer de SDK en opties voordat er bestanden worden aangemaakt.
$targetMajor = [int]([regex]::Match($TargetFramework, '^net(?<major>\d+)').Groups['major'].Value)
$sdkLines = @(& dotnet --list-sdks)
if ($LASTEXITCODE -ne 0 -or $sdkLines.Count -eq 0) {
    throw 'Geen .NET SDK gevonden. Installeer de .NET SDK en probeer opnieuw.'
}

$matchingSdk = $sdkLines | Where-Object {
    $_ -match "^\s*$targetMajor\.\d+\.\d+"
} | Select-Object -First 1

if (-not $matchingSdk) {
    throw "De .NET $targetMajor SDK is niet geïnstalleerd. Gevonden SDK's: $($sdkLines -join ', ')"
}

if ($DatabaseProvider -ne 'None') {
    if ([string]::IsNullOrWhiteSpace($EfCoreVersion)) {
        throw 'Geef bij een databaseprovider ook -EfCoreVersion op, passend bij het gekozen TargetFramework.'
    }

    if ($EfCoreVersion -notmatch '^\d+\.\d+\.\d+(-[A-Za-z0-9.-]+)?$') {
        throw "Ongeldige EF Core-versie '$EfCoreVersion'. Gebruik een expliciete versie, bijvoorbeeld 10.0.0."
    }

    $efMajor = [int]([regex]::Match($EfCoreVersion, '^(?<major>\d+)').Groups['major'].Value)
    if ($efMajor -ne $targetMajor) {
        throw "EF Core $EfCoreVersion past niet bij $TargetFramework. Gebruik een EF Core-hoofdversie die bij het target framework past."
    }
}

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path (Get-Location).Path $ProjectName
}

if (Test-Path -LiteralPath $OutputPath) {
    if (-not (Test-Path -LiteralPath $OutputPath -PathType Container)) {
        throw "OutputPath bestaat, maar is geen map: $OutputPath"
    }

    $existingItems = @(Get-ChildItem -LiteralPath $OutputPath -Force)
    if ($existingItems.Count -gt 0) {
        throw "Doelmap bestaat en is niet leeg: $OutputPath. Kies een lege map of een andere -OutputPath."
    }
}
else {
    New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
}

$solutionRoot = (Resolve-Path -LiteralPath $OutputPath).Path
Push-Location -LiteralPath $solutionRoot

try {
    $srcPath = Join-Path $solutionRoot 'src'
    New-Item -ItemType Directory -Path $srcPath -Force | Out-Null

    # .NET 10+ kiest standaard voor .slnx; vraag expliciet om de klassieke .sln-indeling.
    Invoke-DotNet -Arguments @('new', 'sln', '--name', $ProjectName, '--format', 'sln')

    $apiName = "$ProjectName.Api"
    $applicationName = "$ProjectName.Application"
    $domainName = "$ProjectName.Domain"
    $infrastructureName = "$ProjectName.Infrastructure"
    $toolingName = "$ProjectName.DatabaseTooling"

    $apiPath = Join-Path $srcPath $apiName
    $applicationPath = Join-Path $srcPath $applicationName
    $domainPath = Join-Path $srcPath $domainName
    $infrastructurePath = Join-Path $srcPath $infrastructureName
    $toolingRoot = Join-Path $solutionRoot 'tools'
    $toolingPath = Join-Path $toolingRoot $toolingName

    Invoke-DotNet -Arguments @(
        'new', 'webapi',
        '--name', $apiName,
        '--output', $apiPath,
        '--framework', $TargetFramework,
        '--use-controllers'
    )

    Invoke-DotNet -Arguments @(
        'new', 'classlib',
        '--name', $applicationName,
        '--output', $applicationPath,
        '--framework', $TargetFramework
    )
    Invoke-DotNet -Arguments @(
        'new', 'classlib',
        '--name', $domainName,
        '--output', $domainPath,
        '--framework', $TargetFramework
    )
    Invoke-DotNet -Arguments @(
        'new', 'classlib',
        '--name', $infrastructureName,
        '--output', $infrastructurePath,
        '--framework', $TargetFramework
    )

    New-Item -ItemType Directory -Path $toolingRoot -Force | Out-Null
    Invoke-DotNet -Arguments @(
        'new', 'classlib',
        '--name', $toolingName,
        '--output', $toolingPath,
        '--framework', $TargetFramework
    )

    # Maak de basisfolders voor een feature-gegroepeerde Application-laag.
    # CQRS is alleen een optionele structuur: er wordt geen mediatorbibliotheek
    # of eigen dispatch-mechanisme afgedwongen.
    $apiDtosPath = Join-Path $apiPath 'Dtos'
    $apiRequestsPath = Join-Path $apiDtosPath 'Requests'
    $apiResponsesPath = Join-Path $apiDtosPath 'Responses'
    $apiControllersPath = Join-Path $apiPath 'Controllers'
    $apiMiddlewarePath = Join-Path $apiPath 'Middleware'
    $apiAuthorizationPath = Join-Path $apiPath 'Authorization'
    $apiOpenApiPath = Join-Path $apiPath 'OpenApi'
    $apiHealthChecksPath = Join-Path $apiPath 'HealthChecks'

    $applicationFeaturesPath = Join-Path $applicationPath 'Features'
    $featureCommandsPath = Join-Path $applicationFeaturesPath 'FeatureName\Commands'
    $featureQueriesPath = Join-Path $applicationFeaturesPath 'FeatureName\Queries'
    $featureValidatorsPath = Join-Path $applicationFeaturesPath 'FeatureName\Validators'
    $applicationBehaviorsPath = Join-Path $applicationPath 'Common\Behaviors'
    $applicationResultsPath = Join-Path $applicationPath 'Common\Results'
    $applicationExceptionsPath = Join-Path $applicationPath 'Common\Exceptions'
    $applicationAbstractionsPath = Join-Path $applicationPath 'Abstractions'
    $persistenceAbstractionsPath = Join-Path $applicationAbstractionsPath 'Persistence'
    $externalServiceAbstractionsPath = Join-Path $applicationAbstractionsPath 'ExternalServices'
    $messagingAbstractionsPath = Join-Path $applicationAbstractionsPath 'Messaging'
    $securityAbstractionsPath = Join-Path $applicationAbstractionsPath 'Security'

    $entitiesPath = Join-Path $domainPath 'Entities'
    $valueObjectsPath = Join-Path $domainPath 'ValueObjects'
    $domainEventsPath = Join-Path $domainPath 'Events'
    $domainServicesPath = Join-Path $domainPath 'Services'
    $domainExceptionsPath = Join-Path $domainPath 'Exceptions'
    $enumerationsPath = Join-Path $domainPath 'Enumerations'

    $persistencePath = Join-Path $infrastructurePath 'Persistence'
    $dbContextPath = Join-Path $persistencePath 'Context'
    $configurationPath = Join-Path $persistencePath 'Configurations'
    $migrationsPath = Join-Path $persistencePath 'Migrations'
    $repositoriesPath = Join-Path $persistencePath 'Repositories'
    $integrationsPath = Join-Path $infrastructurePath 'Integrations'
    $cachingPath = Join-Path $infrastructurePath 'Caching'
    $messagingPath = Join-Path $infrastructurePath 'Messaging'
    $identityPath = Join-Path $infrastructurePath 'Identity'

    $toolingScaffoldingPath = Join-Path $toolingPath 'Scaffolding'
    $toolingSqlPath = Join-Path $toolingPath 'Sql'
    $toolingProvidersPath = Join-Path $toolingPath 'Providers'
    $workflowDocsPath = Join-Path $solutionRoot '.github\workflows'
    $architectureDecisionPath = Join-Path $solutionRoot 'docs\architecture-decisions'

    $testRoot = Join-Path $solutionRoot 'tests'
    $domainUnitTestsName = "$ProjectName.Domain.UnitTests"
    $applicationUnitTestsName = "$ProjectName.Application.UnitTests"
    $infrastructureIntegrationTestsName = "$ProjectName.Infrastructure.IntegrationTests"
    $apiIntegrationTestsName = "$ProjectName.Api.IntegrationTests"
    $architectureTestsName = "$ProjectName.Architecture.Tests"
    $contractTestsName = "$ProjectName.Contract.Tests"
    $endToEndTestsName = "$ProjectName.EndToEnd.Tests"
    $domainUnitTestsPath = Join-Path $testRoot $domainUnitTestsName
    $applicationUnitTestsPath = Join-Path $testRoot $applicationUnitTestsName
    $infrastructureIntegrationTestsPath = Join-Path $testRoot $infrastructureIntegrationTestsName
    $apiIntegrationTestsPath = Join-Path $testRoot $apiIntegrationTestsName
    $architectureTestsPath = Join-Path $testRoot $architectureTestsName
    $contractTestsPath = Join-Path $testRoot $contractTestsName
    $endToEndTestsPath = Join-Path $testRoot $endToEndTestsName

    $apiProject = Join-Path $apiPath "$apiName.csproj"
    $applicationProject = Join-Path $applicationPath "$applicationName.csproj"
    $domainProject = Join-Path $domainPath "$domainName.csproj"
    $infrastructureProject = Join-Path $infrastructurePath "$infrastructureName.csproj"
    $toolingProject = Join-Path $toolingPath "$toolingName.csproj"

    $testProjectFiles = @(
        (Join-Path $domainUnitTestsPath "$domainUnitTestsName.csproj"),
        (Join-Path $applicationUnitTestsPath "$applicationUnitTestsName.csproj"),
        (Join-Path $infrastructureIntegrationTestsPath "$infrastructureIntegrationTestsName.csproj"),
        (Join-Path $apiIntegrationTestsPath "$apiIntegrationTestsName.csproj"),
        (Join-Path $architectureTestsPath "$architectureTestsName.csproj"),
        (Join-Path $contractTestsPath "$contractTestsName.csproj"),
        (Join-Path $endToEndTestsPath "$endToEndTestsName.csproj")
    )

    # De classlib-template maakt Class1.cs aan; de solution start met de eigen domein- en use-casecode.
    foreach ($generatedClass in @(
        (Join-Path $applicationPath 'Class1.cs'),
        (Join-Path $domainPath 'Class1.cs'),
        (Join-Path $infrastructurePath 'Class1.cs'),
        (Join-Path $toolingPath 'Class1.cs')
    )) {
        if (Test-Path -LiteralPath $generatedClass) {
            Remove-Item -LiteralPath $generatedClass -Force
        }
    }

    $folderGuidance = @(
        @{ Path = $apiPath; Title = "$apiName - Presentation / WebAPI"; Purpose = 'HTTP-adapter en composition root. Verbindt externe HTTP-contracten met Application en vertaalt uitkomsten naar HTTP.'; Components = @('Program.cs: middleware, dependency-injectionregistratie, authenticatie/autorisatie, OpenAPI, health checks en hostingconfiguratie.', 'Controllers: dunne endpoints; geen bedrijfsregels of directe databaseaanroepen.', 'API-contracten: afzonderlijke request- en responsemodellen; geef Domain-entiteiten en persistence-modellen nooit direct terug.', 'Centrale foutafhandeling met RFC 9457 Problem Details; veilige foutresponses en correlatie-IDs.', 'Configureer rate limiting, CORS, bodylimieten, HTTPS en diagnostische endpoints bewust per omgeving.'); Rules = 'API-modellen horen bij de transportgrens. Vertaal ze naar Application-input en map Application-uitkomsten naar HTTP-statuscodes en responsemodellen.' }
        @{ Path = $apiDtosPath; Title = 'API DTOs en contracten'; Purpose = 'Versiebeheerbare modellen die de WebAPI aan clients aanbiedt.'; Components = @('Requests: JSON-invoer per endpoint/use case.', 'Responses: expliciete uitvoerprojecties per endpoint.', 'Eventuele API-versies en contractvoorbeelden.'); Rules = 'Deze modellen zijn niet hetzelfde als Application-commands/queries of Domain-entiteiten. Voeg alleen velden toe die clients mogen zien of aanleveren.' }
        @{ Path = $apiRequestsPath; Title = 'API requestmodellen'; Purpose = 'Invoermodellen voor HTTP-endpoints.'; Components = @('Requestrecords/classes, syntaxis- en formaatvalidatie en eventuele JSON-converters.'); Rules = 'Controleer hier transportregels zoals required velden, lengte, formaat en maximale invoer. Bedrijfsinvarianten blijven in Application/Domain.' }
        @{ Path = $apiResponsesPath; Title = 'API responsemodellen'; Purpose = 'Publieke uitvoermodellen voor HTTP-clients.'; Components = @('Response DTOs, paginatiemetadata en expliciete projecties.'); Rules = 'Stel geen interne entiteiten, databasevelden, secrets of persoonsgegevens onbedoeld bloot. Beschrijf responses en fouten in OpenAPI.' }
        @{ Path = $apiControllersPath; Title = 'API Controllers'; Purpose = 'HTTP-routes en protocolvertaling.'; Components = @('ControllerBase-afgeleide controllers of dunne endpoint-adapters.', 'Requestbinding, HTTP-statuscodes, headers en mapping naar use cases.'); Rules = 'Injecteer Application-contracten. Houd controllers dun; geen EF Core, repositoryimplementaties of bedrijfslogica.' }
        @{ Path = $apiMiddlewarePath; Title = 'API Middleware'; Purpose = 'Cross-cutting HTTP-verwerking voor ieder verzoek.'; Components = @('Exception-to-ProblemDetails vertaling indien niet met ingebouwde middleware afgehandeld.', 'Requestcorrelatie, logging-/tracecontext en optionele securityheaders.'); Rules = 'Middleware mag geen domeinregels uitvoeren en mag geen gevoelige foutdetails terugsturen.' }
        @{ Path = $apiAuthorizationPath; Title = 'API autorisatie'; Purpose = 'HTTP-endpointbeleid en policies.'; Components = @('Policy- en requirementregistratie, authorization handlers en endpointmetadata.'); Rules = 'Controleer object- en bedrijfscontextgebonden toegang ook in Application; alleen route-attributen zijn daarvoor onvoldoende.' }
        @{ Path = $apiOpenApiPath; Title = 'OpenAPI'; Purpose = 'API-beschrijving, voorbeelden en contractaanpassingen.'; Components = @('OpenAPI-documentconfiguratie, schema-aanpassingen en voorbeelden.'); Rules = 'Houd OpenAPI gelijk aan de implementatie. Publiceer interactieve documentatie in productie alleen na een expliciet toegangs- en informatiebeleid.' }
        @{ Path = $apiHealthChecksPath; Title = 'API health checks'; Purpose = 'Liveness en readiness van de service.'; Components = @('Liveness: proces kan draaien.', 'Readiness: service kan verkeer aannemen en noodzakelijke afhankelijkheden zijn beschikbaar.'); Rules = 'Toon geen secrets, interne configuratie of gedetailleerde afhankelijkheidsfouten aan onbevoegde callers.' }
        @{ Path = $applicationPath; Title = "$applicationName - Application"; Purpose = 'Use cases en applicatiebeleid; vormt de binnenste uitvoerbare applicatielaag.'; Components = @('Features/use cases, CQRS-berichten en handlers waar dat waarde toevoegt.', 'Ports/interfaces voor persistence, externe services, messaging, gebruiker/context en tijd.', 'Use-casevalidatie, autorisatie in context, transacties en resultaatmodellen.', 'Optionele pipeline behaviors voor cross-cutting use-casegedrag.'); Rules = 'Application kent geen ASP.NET Core, API-DTOs, EF Core, Infrastructure-implementaties of leveranciers-SDKs. Application mag Domain gebruiken.' }
        @{ Path = $applicationFeaturesPath; Title = 'Application Features'; Purpose = 'Groepeer code per bedrijfsfunctie/use case (vertical slices).' ; Components = @('Per feature: Commands, Queries, handlers, validators en interne uitvoermodellen.', 'Voorbeeldstructuur FeatureName is een lege startmap en kan worden hernoemd of verwijderd.'); Rules = 'CQRS is optioneel. Gebruik Commands voor wijzigingen en Queries voor lezen; handlers orkestreren en gebruiken Application-ports. Geen EF Core of HTTP-modellen in deze map.' }
        @{ Path = $featureCommandsPath; Title = 'CQRS Commands'; Purpose = 'Optionele requests die een use case uitvoeren en doorgaans toestand wijzigen.'; Components = @('Command als immutable inputrecord.', 'Command handler met use-caseorkestratie.', 'Validatie en expliciet resultaat.'); Rules = 'Een command is een Application-bericht, niet een API request-DTO. Gebruik transacties/idempotentie waar de use case dat vereist. CQRS vereist geen mediatorpakket.' }
        @{ Path = $featureQueriesPath; Title = 'CQRS Queries'; Purpose = 'Optionele read-use cases zonder wijziging van applicatietoestand.'; Components = @('Queryrecord met filter-/paginatiecriteria.', 'Query handler en projectie naar een applicatieresultaat.'); Rules = 'Een query wijzigt geen toestand. Houd resultaatmodellen frameworkonafhankelijk; optimaliseer leesprojecties in Infrastructure achter een port.' }
        @{ Path = $featureValidatorsPath; Title = 'Use-casevalidatie'; Purpose = 'Validatie van Application-input en use-casevoorwaarden.'; Components = @('Validators voor commands/queries en contextafhankelijke controles.'); Rules = 'Syntaxisvalidatie kan ook aan de API-grens plaatsvinden. Domeininvarianten worden door Domain bewaakt. Voeg een validatorlibrary alleen toe als die gekozen is.' }
        @{ Path = $applicationBehaviorsPath; Title = 'CQRS behaviors / pipeline'; Purpose = 'Optionele cross-cutting afhandeling rond handlers.'; Components = @('Validatie, logging, metrics, transactionele pipeline of authorization behavior.'); Rules = 'Alleen gebruiken met een gekozen dispatcher/mediator of een eigen expliciete pipeline. Houd gedrag klein en zichtbaar; laat businessregels in de use case/domain.' }
        @{ Path = $applicationResultsPath; Title = 'Application resultaten'; Purpose = 'Frameworkonafhankelijke representatie van verwachte use-case-uitkomsten.'; Components = @('Result<T>, paginatie- of fouttypen wanneer dit de use cases verduidelijkt.'); Rules = 'Vertaal resultaten in Presentation naar HTTP-statuscodes en Problem Details; gebruik geen HttpResponse- of IActionResult-typen.' }
        @{ Path = $applicationExceptionsPath; Title = 'Application uitzonderingen'; Purpose = 'Applicatiespecifieke uitzonderingen voor uitzonderlijke situaties.'; Components = @('Alleen betekenisvolle exceptiontypen die niet beter als expliciet resultaat zijn gemodelleerd.'); Rules = 'Gebruik uitzonderingen niet voor normale validatie- of bedrijfsuitkomsten. Presentation verzorgt veilige protocolvertaling.' }
        @{ Path = $applicationAbstractionsPath; Title = 'Application ports'; Purpose = 'Contracten voor externe capaciteiten die use cases nodig hebben.'; Components = @('Submappen per capaciteit, bijvoorbeeld persistence, externe services, messaging en security/context.'); Rules = 'Application definieert de interface; Infrastructure levert de implementatie. Definieer alleen ports die door een concrete use case worden gebruikt.' }
        @{ Path = $persistenceAbstractionsPath; Title = 'Persistence ports'; Purpose = 'Opslagcontracten vanuit het perspectief van Application.'; Components = @('Gerichte repositories of read ports per aggregate/use case.', 'Eventuele unit-of-work/transactieabstractie als die werkelijk nodig is.'); Rules = 'Geen EF Core-typen of IQueryable over de grens tenzij daar bewust voor gekozen is. Vermijd generieke repositoryabstracties zonder doel.' }
        @{ Path = $externalServiceAbstractionsPath; Title = 'External service ports'; Purpose = 'Contracten voor externe HTTP-/SaaS-/bestands- of betalingsdiensten.'; Components = @('Interfaces die use cases nodig hebben en frameworkonafhankelijke request/resulttypen.'); Rules = 'Timeout-, retry- en providerdetails horen bij Infrastructure. Herhaal niet-idempotente acties niet blind.' }
        @{ Path = $messagingAbstractionsPath; Title = 'Messaging ports'; Purpose = 'Contracten voor berichten publiceren of ontvangen wanneer async integratie nodig is.'; Components = @('Publisher/consumer contracten, berichttypen en outbox-gerelateerde applicatieabstraheringen.'); Rules = 'Voeg alleen toe bij een concrete integratie. Beschrijf retry, duplicaten, ordering en dead-letter-afhandeling.' }
        @{ Path = $securityAbstractionsPath; Title = 'Application security-context'; Purpose = 'Applicatiecontracten voor huidige gebruiker, claims of toegangsbeslissingen wanneer use cases die context nodig hebben.'; Components = @('Current-user/contextinterface of autorisatieport, zonder ASP.NET Core-principal als verplicht contract.'); Rules = 'Authenticatie gebeurt aan de rand; autorisatie op resource/bedrijfscontext wordt waar nodig in Application gecontroleerd.' }
        @{ Path = $domainPath; Title = "$domainName - Domain"; Purpose = 'Technologieonafhankelijk bedrijfsmodel en algemene bedrijfsregels.'; Components = @('Entiteiten/aggregates, value objects, domeinevents, domeinservices, enumeraties en domeinexceptions.'); Rules = 'Geen referenties naar Application, Presentation, Infrastructure, EF Core, HTTP, logging of netwerkbibliotheken. Bewaak invarianten in het domeinmodel.' }
        @{ Path = $entitiesPath; Title = 'Domain entities en aggregates'; Purpose = 'Bedrijfsobjecten met identiteit en geldigheidsregels.'; Components = @('Entities, aggregate roots en gedrag dat de invariant van de aggregate bewaakt.'); Rules = 'Domeinentiteiten zijn geen API DTOs of EF-specifieke persistence modellen; houd frameworkmapping in Infrastructure.' }
        @{ Path = $valueObjectsPath; Title = 'Domain value objects'; Purpose = 'Onveranderlijke waarden waarvan gelijkheid door inhoud wordt bepaald.'; Components = @('Waarden zoals geld, periode, adres of identificator als het domein die betekenis kent.'); Rules = 'Valideer dat een value object bij constructie geldig is; gebruik geen technisch type zonder domeinbetekenis.' }
        @{ Path = $domainEventsPath; Title = 'Domain events'; Purpose = 'Feiten dat er binnen het domein iets betekenisvols is gebeurd.'; Components = @('Immutable eventtypen en eventueel domeineventafhandeling.'); Rules = 'Onderscheid interne domeinevents van integratieberichten. Publicatie naar externe systemen en betrouwbaarheid horen bij Application/Infrastructure.' }
        @{ Path = $domainServicesPath; Title = 'Domain services'; Purpose = 'Domeinregels die niet natuurlijk bij één entity of value object horen.'; Components = @('Stateless services voor regels die meerdere domeinobjecten betreffen.'); Rules = 'Gebruik dit niet als algemene map voor applicatie-use-cases; die horen in Application.' }
        @{ Path = $domainExceptionsPath; Title = 'Domain exceptions'; Purpose = 'Domeinspecifieke fouten die het schenden van invarianten uitdrukken.'; Components = @('Beperkte set domeinexceptions, indien expliciete domeinresultaten niet passender zijn.'); Rules = 'Bevat geen HTTP-statuscodes, SQL-details of transportinformatie.' }
        @{ Path = $enumerationsPath; Title = 'Domain enumerations'; Purpose = 'Beperkte, betekenisvolle domeinwaarden.'; Components = @('Enums of rijke enumeratieklassen met domeinbetekenis.'); Rules = 'Gebruik geen domeinenum voor technische configuratie die buiten het domein hoort.' }
        @{ Path = $infrastructurePath; Title = "$infrastructureName - Infrastructure"; Purpose = 'Technische adapters die Application-/Domain-ports implementeren.'; Components = @('EF Core persistence, providerconfiguratie en migraties.', 'Externe API-clients, cache, identity- en messagingadapters indien gebruikt.', 'Dependency-injectionregistratie van infrastructuurimplementaties.'); Rules = 'Infrastructure verwijst naar abstraheringen naar binnen. Application/Domain verwijzen nooit terug naar deze library.' }
        @{ Path = $persistencePath; Title = 'Infrastructure persistence'; Purpose = 'EF Core en databaseadapter.'; Components = @('DbContext, entity configurations, migrations en repository/read-portimplementaties.', 'Databaseprovider en providerafhankelijke configuratie.'); Rules = 'DbContext en schema zijn intern. Geef persistence-entiteiten niet terug via de API. Configureer dezelfde provider consistent voor runtime en design-time.' }
        @{ Path = $dbContextPath; Title = 'DbContext'; Purpose = 'EF Core unit-of-work en mapping naar de databasesessie.'; Components = @('ApplicatieDbContext met DbSets en configuratie van modelrelaties.', 'IDesignTimeDbContextFactory indien CLI/tooling de context design-time niet kan maken.'); Rules = 'Plaats DbContext hier in Infrastructure. Gebruik geen productiegeheimen in tooling; laat Application geen EF Core kennen.' }
        @{ Path = $configurationPath; Title = 'EF Core entity configurations'; Purpose = 'Fluent API mapping van Domain/persistence-entiteiten naar schema.'; Components = @('IEntityTypeConfiguration<T> per aggregate/entity of logisch modelonderdeel.'); Rules = 'Houd providerafwijkingen expliciet. Beoordeel gegenereerde migraties op dataverlies en providercompatibiliteit.' }
        @{ Path = $migrationsPath; Title = 'EF Core migrations'; Purpose = 'Versiebeheer van database-schemawijzigingen.'; Components = @('EF Core migration- en snapshotbestanden per provider/workflow.'); Rules = 'Migraties zijn deploymentartefacten; pas ze gecontroleerd toe. Gebruik bij productie bij voorkeur beoordeelde SQL-scripts of migration bundles en een aparte schemarechtenidentiteit.' }
        @{ Path = $repositoriesPath; Title = 'Persistence adapters'; Purpose = 'Implementaties van persistence ports uit Application.'; Components = @('Gerichte repositories, read adapters en databaseprojecties.'); Rules = 'Plaats contracten in Application en implementaties hier. Houd queries en transacties passend bij de use-caseconsistentiegrens.' }
        @{ Path = $integrationsPath; Title = 'Externe integraties'; Purpose = 'Provider-/leverancierspecifieke clients en adapters.'; Components = @('Typed HttpClient-configuratie, serialisatie, foutvertaling en resiliencebeleid.'); Rules = 'Behandel responses als onbetrouwbare invoer; stel timeouts in en gebruik retries alleen bij tijdelijke fouten en veilige herhaalbaarheid.' }
        @{ Path = $cachingPath; Title = 'Caching adapters'; Purpose = 'Optionele cache-implementaties en cachebeleid.'; Components = @('Cacheclients, key-/expirybeleid en invalidatie.'); Rules = 'Cache geen gevoelige data onveilig; houd autorisatiecontext, consistentie en invalidatie expliciet.' }
        @{ Path = $messagingPath; Title = 'Messaging adapters'; Purpose = 'Optionele broker-/queue-implementaties.'; Components = @('Consumers, publishers, serialisatie, outbox/inbox en dead-letter-afhandeling waar nodig.'); Rules = 'Definieer idempotentie, retries, duplicaatverwerking en versiebeheer van berichten.' }
        @{ Path = $identityPath; Title = 'Identity adapters'; Purpose = 'Technische integratie met identity-provider of tokenvalidatie-instellingen.'; Components = @('Providerconfiguratie en technische identity-integraties.'); Rules = 'Bewaar secrets buiten de repository. Houd authenticatie-instellingen gescheiden van domeinregels.' }
        @{ Path = $toolingPath; Title = "$toolingName - DatabaseTooling"; Purpose = 'Ontwikkel-/deploymenthulpmiddel voor eigen herhaalbare database- of scaffoldworkflows.'; Components = @('Scaffolding, providergerichte SQL-generatie en migratiehelpers indien het project die zelf nodig heeft.', 'Kan Infrastructure en daarmee de DbContext/migraties gebruiken.'); Rules = 'Geen runtime-afhankelijkheid van Api/Application/Domain; niet opnemen in de productiehost. Een class library voert zichzelf niet uit; voeg alleen indien nodig een console-entrypoint toe.' }
        @{ Path = $toolingScaffoldingPath; Title = 'Database scaffolding'; Purpose = 'Eigen herhaalbare scaffolding- of codegeneratie.'; Components = @('Generators/templates en gecontroleerde codegeneratieregels.'); Rules = 'Leg output, overwritegedrag en providerbeperkingen vast; schrijf niet ongemerkt over handgeschreven code.' }
        @{ Path = $toolingSqlPath; Title = 'SQL tooling'; Purpose = 'Ontwikkel-/deployhelpers voor beoordeelde SQL-bestanden.'; Components = @('SQL-generatie, validatie of bundeling, alleen indien nodig.'); Rules = 'SQL is providerafhankelijk. Beoordeel scripts op dataverlies en voer ze uit met beperkte rechten.' }
        @{ Path = $toolingProvidersPath; Title = 'Provider-specifieke tooling'; Purpose = 'Gescheiden databaseworkflow per provider.'; Components = @('Providerconfiguratie/generatie voor SQL Server of PostgreSQL wanneer ondersteund.'); Rules = 'Behandel providerafhankelijke migrations/scripts als aparte workflows; meng dialecten niet.' }
        @{ Path = $workflowDocsPath; Title = 'CI/CD workflows'; Purpose = 'Versiebeheerde build-, kwaliteits- en deploymentautomatisering.'; Components = @('CI: restore, build, relevante tests, formatting/analyzer-controles en dependency/security scanning.', 'Deployment: omgevingsscheiding, secret-injectie, database-migratieplan, health checks en rollbackstrategie.'); Rules = 'Gebruik least privilege, pin acties/dependencies volgens teambeleid en houd productiegeheimen buiten YAML. Voeg deploystappen pas toe met goedgekeurde omgevings- en releasevoorwaarden.' }
        @{ Path = $architectureDecisionPath; Title = 'Architecture Decision Records'; Purpose = 'Beknopte registratie van architectuurkeuzes en bewuste afwijkingen.'; Components = @('Een ADR per belangrijke keuze met context, besluit, gevolgen/risicos en status.', 'Herzieningsdatum en eigenaar voor keuzes die kunnen verouderen.'); Rules = 'Leg ook vast waarom optionele patronen zoals CQRS, mediator, repository, messaging of een provider wel of niet zijn gekozen.' }
        @{ Path = $testRoot; Title = 'Tests'; Purpose = 'Testprojecten voor de afgesproken kwaliteitsstrategie.'; Components = @('Domain en Application unit tests.', 'Infrastructure- en API-integratietests.', 'Contract-, security-, end-to-end- en architectuurcontroles.'); Rules = 'Bepaal per categorie eigenaar, uitvoerfrequentie en releaseblokkade. Unit tests gebruiken geen echte infrastructuur. Integratietests gebruiken gecontroleerde testvoorzieningen en geheimen buiten broncode.' }
    )

    foreach ($folder in $folderGuidance) {
        $contentLines = [System.Collections.Generic.List[string]]::new()
        $contentLines.Add("# $($folder.Title)")
        $contentLines.Add('')
        $contentLines.Add('## Doel')
        $contentLines.Add($folder.Purpose)
        $contentLines.Add('')
        $contentLines.Add('## Onderdelen')
        foreach ($component in $folder.Components) {
            $contentLines.Add("- $component")
        }
        $contentLines.Add('')
        $contentLines.Add('## Afspraken')
        $contentLines.Add($folder.Rules)
        $contentLines.Add('')
        $content = $contentLines -join "`n"
        New-DocumentedDirectory -Path $folder.Path -Content $content
    }

    foreach ($testProject in @(
        @{ Name = $domainUnitTestsName; Path = $domainUnitTestsPath; References = @($domainProject); Guide = 'Unit tests voor entities, value objects, invarianten en domeinservices. Gebruik geen database of webhost.' },
        @{ Name = $applicationUnitTestsName; Path = $applicationUnitTestsPath; References = @($applicationProject, $domainProject); Guide = 'Unit tests voor commands/queries, handlers, use-casevalidatie en autorisatie. Vervang ports door test doubles; test domeinregels ook geïsoleerd.' },
        @{ Name = $infrastructureIntegrationTestsName; Path = $infrastructureIntegrationTestsPath; References = @($infrastructureProject); Guide = 'Integratietests voor DbContext, providerconfiguratie, repositories, migraties en externe adapters. Gebruik een geïsoleerde database/testcontainer of passende provider; EF InMemory vervangt geen relationele database.' },
        @{ Name = $apiIntegrationTestsName; Path = $apiIntegrationTestsPath; References = @($apiProject); Guide = 'HTTP-integratietests voor routing, JSON-contracten, middleware, authenticatie/autorisatie, Problem Details en kritieke endpoints.' },
        @{ Name = $architectureTestsName; Path = $architectureTestsPath; References = @($applicationProject, $domainProject, $infrastructureProject, $apiProject); Guide = 'Optionele architectuurtests voor verboden projectreferenties en afhankelijkheidsregels. Kies zelf een architectuurtestbibliotheek of controleer de projectgrafiek.' },
        @{ Name = $contractTestsName; Path = $contractTestsPath; References = @($apiProject); Guide = 'Optionele controles van OpenAPI, responsevoorbeelden en compatibiliteit met gepubliceerde API-contracten. Leg vast welke wijzigingen compatibel zijn en hoe clients worden gewaarschuwd.' },
        @{ Name = $endToEndTestsName; Path = $endToEndTestsPath; References = @($apiProject); Guide = 'End-to-endcontroles van kritieke gebruikers- en bedrijfsstromen in een representatieve omgeving. Voeg alleen wanneer nodig een host/test-serverpackage en gecontroleerde afhankelijkheden toe.' }
    )) {
        Invoke-DotNet -Arguments @(
            'new', 'xunit',
            '--name', $testProject.Name,
            '--output', $testProject.Path,
            '--framework', $TargetFramework
        )

        $generatedTest = Join-Path $testProject.Path 'UnitTest1.cs'
        if (Test-Path -LiteralPath $generatedTest) {
            Remove-Item -LiteralPath $generatedTest -Force
        }

        $testGuide = @(
            "# $($testProject.Name)", '', '## Doel', $testProject.Guide, '',
            '## Afspraken',
            '- Gebruik testnamen die gedrag en verwachting beschrijven.',
            '- Houd testdata deterministisch en secrets/configuratie buiten versiebeheer.',
            '- Voeg testpackages alleen toe wanneer de gekozen teststrategie ze nodig heeft.', ''
        ) -join "`n"
        New-DocumentedDirectory -Path $testProject.Path -Content $testGuide
        if ($testProject.References.Count -gt 0) {
            Invoke-DotNet -Arguments (@('reference', 'add') + $testProject.References + @('--project', (Join-Path $testProject.Path "$($testProject.Name).csproj")))
        }
    }

    $solutionFile = Get-ChildItem -LiteralPath $solutionRoot -File |
        Where-Object { $_.Extension -eq '.sln' } |
        Select-Object -First 1

    if (-not $solutionFile) {
        throw "De .NET SDK heeft geen .sln-bestand aangemaakt in $solutionRoot."
    }

    $projectFiles = @($apiProject, $applicationProject, $domainProject, $infrastructureProject)
    $projectFiles += $toolingProject
    $projectFiles += $testProjectFiles
    Invoke-DotNet -Arguments (@('sln', $solutionFile.FullName, 'add') + $projectFiles)

    # Afhankelijkheden wijzen naar binnen:
    # Application -> Domain
    # Infrastructure -> Application en Domain
    # Api -> Application en Infrastructure (composition root)
    Invoke-DotNet -Arguments @(
        'reference', 'add', $domainProject,
        '--project', $applicationProject
    )
    Invoke-DotNet -Arguments @(
        'reference', 'add', $applicationProject, $domainProject,
        '--project', $infrastructureProject
    )
    Invoke-DotNet -Arguments @(
        'reference', 'add', $applicationProject, $infrastructureProject,
        '--project', $apiProject
    )

    # Tooling kan Infrastructure en de DbContext gebruiken, maar maakt geen deel uit van de runtime-app.
    Invoke-DotNet -Arguments @(
        'reference', 'add', $infrastructureProject,
        '--project', $toolingProject
    )

    if ($DatabaseProvider -ne 'None') {
        $providerPackage = switch ($DatabaseProvider) {
            'SqlServer' { 'Microsoft.EntityFrameworkCore.SqlServer' }
            'PostgreSQL' { 'Npgsql.EntityFrameworkCore.PostgreSQL' }
        }

        Invoke-DotNet -Arguments @(
            'package', 'add', $providerPackage,
            '--version', $EfCoreVersion,
            '--project', $infrastructureProject
        )
    }

    # Centraliseer NuGet-versies in de solution-root. PackageReference-items blijven
    # in het project dat de dependency gebruikt; de versie komt uit Directory.Packages.props.
    $centralVersions = [ordered]@{}
    foreach ($projectFile in $projectFiles) {
        $projectXml = [System.Xml.XmlDocument]::new()
        $projectXml.PreserveWhitespace = $true
        $projectXml.Load($projectFile)
        $projectChanged = $false

        foreach ($packageReference in @($projectXml.SelectNodes('//PackageReference'))) {
            $packageId = $packageReference.GetAttribute('Include')
            if ([string]::IsNullOrWhiteSpace($packageId)) {
                continue
            }

            $packageVersion = $packageReference.GetAttribute('Version')
            if ([string]::IsNullOrWhiteSpace($packageVersion)) {
                $versionNode = $packageReference.SelectSingleNode('Version')
                if ($versionNode) {
                    $packageVersion = $versionNode.InnerText
                    [void]$packageReference.RemoveChild($versionNode)
                    $projectChanged = $true
                }
            }

            if ([string]::IsNullOrWhiteSpace($packageVersion)) {
                if (-not $centralVersions.Contains($packageId)) {
                    throw "PackageReference '$packageId' in '$projectFile' heeft geen versie om centraal vast te leggen."
                }
                continue
            }

            if ($centralVersions.Contains($packageId) -and $centralVersions[$packageId] -ne $packageVersion) {
                throw "Package '$packageId' heeft verschillende versies in de solution. Centraliseer deze eerst naar één versie."
            }

            $centralVersions[$packageId] = $packageVersion
            if ($packageReference.HasAttribute('Version')) {
                [void]$packageReference.RemoveAttribute('Version')
                $projectChanged = $true
            }
        }

        if ($projectChanged) {
            $projectXml.Save($projectFile)
        }
    }

    $packagePropsLines = [System.Collections.Generic.List[string]]::new()
    $packagePropsLines.Add('<Project>')
    $packagePropsLines.Add('  <PropertyGroup>')
    $packagePropsLines.Add('    <ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>')
    $packagePropsLines.Add('  </PropertyGroup>')
    $packagePropsLines.Add('  <ItemGroup>')
    foreach ($packageId in @($centralVersions.Keys | Sort-Object)) {
        $packagePropsLines.Add(('    <PackageVersion Include="{0}" Version="{1}" />' -f $packageId, $centralVersions[$packageId]))
    }
    $packagePropsLines.Add('  </ItemGroup>')
    $packagePropsLines.Add('  <ItemGroup>')
    $packagePropsLines.Add('    <!-- EF Core package marker: add chosen versions here, then add PackageReference items to Infrastructure.csproj. -->')
    $packagePropsLines.Add('    <!-- Uncomment only the packages you use and replace x.y.z with the chosen compatible version:')
    $packagePropsLines.Add('    <PackageVersion Include="Microsoft.EntityFrameworkCore" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="Microsoft.EntityFrameworkCore.SqlServer" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="Npgsql.EntityFrameworkCore.PostgreSQL" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="Microsoft.EntityFrameworkCore.Design" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="Microsoft.EntityFrameworkCore.Tools" Version="x.y.z" />')
    $packagePropsLines.Add('    -->')
    $packagePropsLines.Add('    <!-- Optional CQRS/validation markers. Add a matching PackageReference only when a library is selected:')
    $packagePropsLines.Add('    <PackageVersion Include="MediatR" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="FluentValidation" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="Microsoft.AspNetCore.Mvc.Testing" Version="x.y.z" />')
    $packagePropsLines.Add('    <PackageVersion Include="NetArchTest.Rules" Version="x.y.z" />')
    $packagePropsLines.Add('    -->')
    $packagePropsLines.Add('  </ItemGroup>')
    $packagePropsLines.Add('</Project>')

    Set-Content -LiteralPath (Join-Path $solutionRoot 'Directory.Packages.props') -Value $packagePropsLines -Encoding utf8

    $readmeLines = @(
        "# $ProjectName", '',
        'Starttemplate voor een .NET WebAPI met Clean Architecture-projectgrenzen.', '',
        '## Projecten', '',
        "- ``src/$apiName``: HTTP-presentatie, API DTOs, middleware en composition root.",
        "- ``src/$applicationName``: use cases, ports en optionele CQRS-features.",
        "- ``src/$domainName``: domeinmodel en bedrijfsinvarianten.",
        "- ``src/$infrastructureName``: EF Core en technische adapters.",
        "- ``tools/$toolingName``: optionele ontwikkel-/deploymenttooling; geen runtime-project.",
        '- `tests/`: unit-, integratie-, contract-, end-to-end- en architectuurtestprojecten; houd alleen de relevante projecten.', '',
        '## Afhankelijkheden', '',
        '- Presentation -> Application -> Domain.',
        '- Infrastructure implementeert ports uit Application/Domain.',
        '- Alleen de composition root in Api registreert concrete infrastructuurimplementaties.',
        '- DatabaseTooling mag Infrastructure gebruiken; runtime-projecten verwijzen niet naar DatabaseTooling.', '',
        '## CQRS', '',
        'De Application-map bevat een feature-gegroepeerde startstructuur voor Commands en Queries. CQRS en een mediator zijn optioneel. Voeg alleen de dispatcher-/mediator- en validatiebibliotheken toe die het project bewust kiest; registreer hun versies centraal in Directory.Packages.props.', '',
        '## Lokaal ontwikkelen', '',
        "1. Configureer omgevingsspecifieke instellingen voor ``$apiName``. Gebruik User Secrets of een secret store voor geheimen.",
        "2. Voeg de gekozen EF Core-provider en compatibele packages toe aan ``$infrastructureName`` en Directory.Packages.props.",
        '3. Voer `dotnet restore` en `dotnet build` uit.',
        "4. Start de API met ``dotnet run --project src/$apiName``.",
        '5. Voer relevante tests uit met `dotnet test`.', '',
        '## Databasewijzigingen', '',
        'Plaats DbContext, providerconfiguratie en EF Core-migraties in Infrastructure. Gebruik DatabaseTooling alleen voor eigen herhaalbare tooling. Beoordeel gegenereerde migraties/scripts en gebruik voor productie een gecontroleerde deploymentidentiteit met schemarechten.', '',
        '## Belangrijke aandachtspunten', '',
        '- Configureer authenticatie en resource-/objectautorisatie voordat niet-publieke endpoints worden vrijgegeven.',
        '- Beheer CORS, rate limiting, payloadlimieten, timeouts, secrets en health checks per omgeving.',
        '- Gebruik Problem Details (RFC 9457) voor HTTP-fouten; lek geen interne foutdetails.',
        '- Houd OpenAPI synchroon met de API en bewaak compatibiliteit bij contractwijzigingen.',
        '- Vul de `.inhoud`-bestanden aan met projectspecifieke keuzes en verwijder ongebruikte mappen of projecten.'
    )
    Set-Content -LiteralPath (Join-Path $solutionRoot 'README.md') -Value $readmeLines -Encoding utf8

    Write-Host ''
    Write-Host 'Solutionstructuur is aangemaakt:' -ForegroundColor Green
    Write-Host '  README.md (projectstart en architectuurafspraken)'
    Write-Host "  $($solutionFile.Name)"
    Write-Host '  Directory.Packages.props (centrale NuGet-versies; EF Core-marker opgenomen)'
    Write-Host "  src\$apiName"
    Write-Host "  src\$applicationName\Features (Commands, Queries, validators, behaviors and ports)"
    Write-Host "  src\$domainName (Entities, ValueObjects, Events and business rules)"
    Write-Host "  src\$infrastructureName\Persistence (DbContext, Configurations, Repositories, Migrations)"
    Write-Host "  tools\$toolingName (DatabaseTooling; verwijst naar Infrastructure)"
    Write-Host '  tests (unit, integration, contract, end-to-end and architecture test projects)'
    Write-Host '  .inhoud files (responsibilities, components and dependency rules per folder/project)'
    Write-Host ''
    Write-Host "Target framework: $TargetFramework"
    Write-Host "Databaseprovider: $DatabaseProvider"
    if ($DatabaseProvider -ne 'None') {
        Write-Host "EF Core-versie: $EfCoreVersion"
    }
    Write-Host ''
    Write-Host 'Let op: voeg API-contracten, use-cases, domeinmodellen en databaseconfiguratie toe aan de bijbehorende projecten.'
}
finally {
    Pop-Location
}




