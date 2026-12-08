param(
    [switch]$DryRun,
    [switch]$SkipExport,
    [string]$UserVersion,
    [string]$Channel = 'jbautista/mapwa:web',
    [string]$GodotPath
)

$ErrorActionPreference = 'Stop'

$projectRoot = $PSScriptRoot
$webZip = Join-Path $projectRoot 'godot/build/mapwa-web.zip'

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

function Get-DeployUserVersion {
    if ($UserVersion) {
        return $UserVersion
    }

    if ($env:GITHUB_SHA) {
        return $env:GITHUB_SHA.Substring(0, [Math]::Min(12, $env:GITHUB_SHA.Length))
    }

    $gitVersion = (& git rev-parse --short=12 HEAD 2>$null)
    if ($LASTEXITCODE -eq 0 -and $gitVersion) {
        return $gitVersion.Trim()
    }

    return Get-Date -Format 'yyyyMMdd-HHmmss'
}

$resolvedUserVersion = Get-DeployUserVersion

$butlerArgs = @('push')
if ($DryRun) {
    $butlerArgs += '--dry-run'
}
$butlerArgs += @($webZip, $Channel, '--userversion', $resolvedUserVersion)

Write-Host "Deploying $webZip to $Channel (version: $resolvedUserVersion)"

& butler @butlerArgs
if ($LASTEXITCODE -ne 0) {
    throw "butler push failed. Exit code: $LASTEXITCODE"
}
