param(
    [switch]$DryRun,
    [switch]$SkipExport,
    [ValidateSet('staging', 'prod')]
    [string]$Environment = 'prod',
    [string]$UserVersion,
    [string]$Channel,
    [string]$ZipPath,
    [string]$GodotPath,
    [string]$ButlerPath = 'butler'
)

$ErrorActionPreference = 'Stop'

$projectRoot = $PSScriptRoot
$webZip = if (-not [string]::IsNullOrWhiteSpace($ZipPath)) { $ZipPath } else { Join-Path $projectRoot 'godot/build/mapwa-web.zip' }

if (-not $SkipExport) {
    $exportArgs = @('-ExportWeb')
    if ($GodotPath) {
        $exportArgs += @('-GodotPath', $GodotPath)
    }
    & (Join-Path $projectRoot 'run-godot.ps1') @exportArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Web export failed. Exit code: $LASTEXITCODE"
    }
}

if (-not (Test-Path -LiteralPath $webZip) -or (Get-Item -LiteralPath $webZip).Length -le 0) {
    throw "Web export archive not found or empty: $webZip"
}

function Get-DeployChannel {
    if (-not [string]::IsNullOrWhiteSpace($Channel)) {
        return $Channel.Trim()
    }

    if ($Environment -eq 'staging') {
        if (-not [string]::IsNullOrWhiteSpace($env:ITCH_STAGING_CHANNEL)) {
            return $env:ITCH_STAGING_CHANNEL.Trim()
        }
        return 'jbautista/mapwa-staging:web'
    }

    if (-not [string]::IsNullOrWhiteSpace($env:ITCH_PROD_CHANNEL)) {
        return $env:ITCH_PROD_CHANNEL.Trim()
    }
    return 'jbautista/mapwa:web'
}

function Get-BaseVersion {
    if (-not [string]::IsNullOrWhiteSpace($env:GITHUB_SHA)) {
        $sha = $env:GITHUB_SHA.Trim()
        return $sha.Substring(0, [Math]::Min(12, $sha.Length))
    }

    $gitVersion = (& git rev-parse --short=12 HEAD 2>$null)
    if ($LASTEXITCODE -eq 0 -and $gitVersion) {
        return "$gitVersion".Trim()
    }

    return Get-Date -Format 'yyyyMMdd-HHmmss'
}

function Get-DeployUserVersion {
    if (-not [string]::IsNullOrWhiteSpace($UserVersion)) {
        return $UserVersion.Trim()
    }

    $baseVersion = Get-BaseVersion
    if ($Environment -eq 'staging') {
        return "staging-$baseVersion"
    }

    return $baseVersion
}

$resolvedChannel = Get-DeployChannel
$resolvedUserVersion = Get-DeployUserVersion

$butlerArgs = @('push')
if ($DryRun) {
    $butlerArgs += '--dry-run'
}
$butlerArgs += @($webZip, $resolvedChannel, '--userversion', $resolvedUserVersion)

Write-Host "Deploying $webZip to $resolvedChannel (environment: $Environment, version: $resolvedUserVersion)"

& $ButlerPath @butlerArgs
if ($LASTEXITCODE -ne 0) {
    throw "butler push failed. Exit code: $LASTEXITCODE"
}
