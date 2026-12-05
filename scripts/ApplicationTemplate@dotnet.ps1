<#
.SYNOPSIS
    Maakt een nieuwe .NET WebAPI-solution met expliciete Clean Architecture-projectgrenzen.

.DESCRIPTION
    Genereert een solution met Api, Application, Domain, Infrastructure en DatabaseTooling.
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

    # Houd domeinentiteiten en externe API-DTO's in hun eigen architectuurlaag.
    $entitiesPath = Join-Path $domainPath 'Entities'
    $dtosPath = Join-Path $apiPath 'Dtos'

    New-Item -ItemType Directory -Path $entitiesPath -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $entitiesPath '.placeholder') -Force | Out-Null

    New-Item -ItemType Directory -Path $dtosPath -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $dtosPath '.placeholder') -Force | Out-Null

    $apiProject = Join-Path $apiPath "$apiName.csproj"
    $applicationProject = Join-Path $applicationPath "$applicationName.csproj"
    $domainProject = Join-Path $domainPath "$domainName.csproj"
    $infrastructureProject = Join-Path $infrastructurePath "$infrastructureName.csproj"
    $toolingProject = Join-Path $toolingPath "$toolingName.csproj"

    $solutionFile = Get-ChildItem -LiteralPath $solutionRoot -File |
        Where-Object { $_.Extension -eq '.sln' } |
        Select-Object -First 1

    if (-not $solutionFile) {
        throw "De .NET SDK heeft geen .sln-bestand aangemaakt in $solutionRoot."
    }

    $projectFiles = @($apiProject, $applicationProject, $domainProject, $infrastructureProject)
    $projectFiles += $toolingProject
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
    $packagePropsLines.Add('  </ItemGroup>')
    $packagePropsLines.Add('</Project>')

    Set-Content -LiteralPath (Join-Path $solutionRoot 'Directory.Packages.props') -Value $packagePropsLines -Encoding utf8

    Write-Host ''
    Write-Host 'Solutionstructuur is aangemaakt:' -ForegroundColor Green
    Write-Host "  $($solutionFile.Name)"
    Write-Host '  Directory.Packages.props (centrale NuGet-versies; EF Core-marker opgenomen)'
    Write-Host "  src\$apiName"
    Write-Host "  src\$applicationName"
    Write-Host "  src\$domainName"
    Write-Host "  src\$infrastructureName"
    Write-Host "  tools\$toolingName (DatabaseTooling; verwijst naar Infrastructure)"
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


