# Exercise run-deploy.ps1 and update_dev_pages.ps1 at their process boundaries without network or Butler.
$ErrorActionPreference = 'Stop'

$deployScriptPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../run-deploy.ps1'))
$pagesScriptPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../tools/update_dev_pages.ps1'))
$shellPath = (Get-Process -Id $PID).Path
$probeRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../build'))
New-Item -ItemType Directory -Path $probeRoot -Force | Out-Null

$probeId = [guid]::NewGuid().ToString('N')
$workDir = Join-Path $probeRoot "deploy-probe-$probeId"
$butlerProbe = Join-Path $workDir 'butler-probe.ps1'
$stubZip = Join-Path $workDir 'stub-web.zip'
$missingZip = Join-Path $workDir 'missing-web.zip'
$webSrcDir = Join-Path $workDir 'web-src'
$incompleteSrcDir = Join-Path $workDir 'web-incomplete'
$pagesDir = Join-Path $workDir 'gh-pages'
$githubOutFile = Join-Path $workDir 'github-output.txt'

New-Item -ItemType Directory -Path $workDir -Force | Out-Null
New-Item -ItemType Directory -Path $webSrcDir -Force | Out-Null
New-Item -ItemType Directory -Path $incompleteSrcDir -Force | Out-Null

Set-Content -LiteralPath $stubZip -Value 'PK-stub-archive'
foreach ($fileName in @('index.html', 'index.js', 'index.wasm', 'index.pck')) {
    Set-Content -LiteralPath (Join-Path $webSrcDir $fileName) -Value "stub-$fileName"
}
Set-Content -LiteralPath (Join-Path $incompleteSrcDir 'index.html') -Value 'stub-only-html'

function Invoke-ScriptProcess([string]$ScriptFile, [string[]]$ScriptArgs, [hashtable]$EnvOverrides = @{}) {
    $savedEnv = @{}
    $managedKeys = @('GITHUB_SHA', 'ITCH_STAGING_CHANNEL', 'ITCH_PROD_CHANNEL', 'GITHUB_OUTPUT')
    foreach ($key in $managedKeys) {
        $savedEnv[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $null, 'Process')
    }
    foreach ($entry in $EnvOverrides.GetEnumerator()) {
        [Environment]::SetEnvironmentVariable($entry.Key, $entry.Value, 'Process')
    }

    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = @(& $shellPath -NoProfile -File $ScriptFile @ScriptArgs 2>&1 | ForEach-Object { "$_" })
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousPreference
        foreach ($key in $managedKeys) {
            [Environment]::SetEnvironmentVariable($key, $savedEnv[$key], 'Process')
        }
    }
    return @{
        Output   = $output
        ExitCode = $exitCode
    }
}

function Assert-Condition([bool]$Condition, [string]$Message, [string[]]$Output = @()) {
    if (-not $Condition) {
        $details = if ($Output.Count -gt 0) { " Output:`n" + ($Output -join [Environment]::NewLine) } else { '' }
        throw "$Message$details"
    }
}

$passedCount = 0

try {
    Set-Content -LiteralPath $butlerProbe -Value 'Write-Output ("BUTLER_ARGS=" + ($args -join "|")); exit 0'

    # 1. Default prod deployment
    $res = Invoke-ScriptProcess $deployScriptPath @('-SkipExport', '-ZipPath', $stubZip, '-ButlerPath', $butlerProbe) @{
        GITHUB_SHA = '9aa00f7a605200940bce3027a567b782'
    }
    Assert-Condition ($res.ExitCode -eq 0) 'Default prod deploy should succeed.' $res.Output
    Assert-Condition ([bool]($res.Output -match [regex]::Escape("BUTLER_ARGS=push|$stubZip|jbautista/mapwa:web|--userversion|9aa00f7a6052"))) 'Default prod deploy arguments mismatch.' $res.Output
    Write-Host 'PASS: Default prod itch.io deploy targets jbautista/mapwa:web'
    $passedCount++

    # 2. Staging deployment default channel & version prefix
    $res = Invoke-ScriptProcess $deployScriptPath @('-SkipExport', '-Environment', 'staging', '-DryRun', '-ZipPath', $stubZip, '-ButlerPath', $butlerProbe) @{
        GITHUB_SHA = 'ca4d71c4d7b81dfc15d1a98baa07534a'
    }
    Assert-Condition ($res.ExitCode -eq 0) 'Staging deploy should succeed.' $res.Output
    Assert-Condition ([bool]($res.Output -match [regex]::Escape("BUTLER_ARGS=push|--dry-run|$stubZip|jbautista/mapwa-staging:web|--userversion|staging-ca4d71c4d7b8"))) 'Staging deploy arguments mismatch.' $res.Output
    Write-Host 'PASS: Staging itch.io deploy targets jbautista/mapwa-staging:web with staging- prefix'
    $passedCount++

    # 3. Environment variable channel overrides & explicit -Channel precedence
    $res = Invoke-ScriptProcess $deployScriptPath @('-SkipExport', '-Environment', 'staging', '-ZipPath', $stubZip, '-ButlerPath', $butlerProbe) @{
        GITHUB_SHA           = '1122334455667788'
        ITCH_STAGING_CHANNEL = 'customuser/mapwa-stg:html5'
    }
    Assert-Condition ($res.ExitCode -eq 0) 'ITCH_STAGING_CHANNEL override should succeed.' $res.Output
    Assert-Condition ([bool]($res.Output -match [regex]::Escape('customuser/mapwa-stg:html5|--userversion|staging-112233445566'))) 'ITCH_STAGING_CHANNEL was not applied.' $res.Output

    $resExplicit = Invoke-ScriptProcess $deployScriptPath @('-SkipExport', '-Environment', 'staging', '-Channel', 'explicit/game:web', '-UserVersion', 'v1.2.3-rc1', '-ZipPath', $stubZip, '-ButlerPath', $butlerProbe) @{
        ITCH_STAGING_CHANNEL = 'customuser/mapwa-stg:html5'
    }
    Assert-Condition ($resExplicit.ExitCode -eq 0) 'Explicit -Channel and -UserVersion should succeed.' $resExplicit.Output
    Assert-Condition ([bool]($resExplicit.Output -match [regex]::Escape('explicit/game:web|--userversion|v1.2.3-rc1'))) 'Explicit -Channel/-UserVersion should override defaults.' $resExplicit.Output
    Write-Host 'PASS: Channel environment variables and explicit parameter overrides follow precedence'
    $passedCount++

    # 4. Missing zip and nonzero butler exit codes fail
    $resMissing = Invoke-ScriptProcess $deployScriptPath @('-SkipExport', '-ZipPath', $missingZip, '-ButlerPath', $butlerProbe)
    Assert-Condition ($resMissing.ExitCode -ne 0) 'Missing Web archive must return nonzero exit code.' $resMissing.Output

    Set-Content -LiteralPath $butlerProbe -Value 'Write-Error "simulated butler failure"; exit 9'
    $resButlerFail = Invoke-ScriptProcess $deployScriptPath @('-SkipExport', '-ZipPath', $stubZip, '-ButlerPath', $butlerProbe)
    Assert-Condition ($resButlerFail.ExitCode -ne 0) 'Butler failure must return nonzero exit code.' $resButlerFail.Output
    Write-Host 'PASS: Missing archive and Butler failures propagate nonzero exit codes'
    $passedCount++

    # 5. Publish multiple feature/* previews to gh-pages tree
    $resPubA = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Publish',
        '-PagesRoot', $pagesDir,
        '-Branch', 'feature/class-whiteboards',
        '-SourceDir', $webSrcDir,
        '-CommitSha', 'abcdef1234567890',
        '-RepoSlug', 'Jasutinb/mapwa'
    ) @{ GITHUB_OUTPUT = $githubOutFile }
    Assert-Condition ($resPubA.ExitCode -eq 0) 'Publishing feature/class-whiteboards should succeed.' $resPubA.Output
    Assert-Condition (Test-Path -LiteralPath (Join-Path $pagesDir '.nojekyll')) 'Root .nojekyll should be created.'
    Assert-Condition (Test-Path -LiteralPath (Join-Path $pagesDir 'dev/class-whiteboards/index.wasm')) 'Preview index.wasm should be copied.'
    Assert-Condition (Test-Path -LiteralPath (Join-Path $pagesDir 'dev/class-whiteboards/build-meta.json')) 'Preview build-meta.json should be created.'
    $ghOutContent = Get-Content -LiteralPath $githubOutFile -Raw
    Assert-Condition ($ghOutContent -match 'preview_url=https://jasutinb\.github\.io/mapwa/dev/class-whiteboards/') 'GITHUB_OUTPUT should record preview_url.' @($ghOutContent)
    Write-Host 'PASS: Publish feature/* creates isolated dev/<slug>/ preview, metadata, and GITHUB_OUTPUT'
    $passedCount++

    # 6. Collision-safe slugification between feature/ui/hud and feature/ui-hud
    $resColl1 = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Publish',
        '-PagesRoot', $pagesDir,
        '-Branch', 'feature/ui/hud',
        '-SourceDir', $webSrcDir,
        '-CommitSha', '111111111111',
        '-RepoSlug', 'Jasutinb/mapwa'
    )
    Assert-Condition ($resColl1.ExitCode -eq 0) 'Publishing feature/ui/hud should succeed.' $resColl1.Output

    $resColl2 = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Publish',
        '-PagesRoot', $pagesDir,
        '-Branch', 'feature/ui-hud',
        '-SourceDir', $webSrcDir,
        '-CommitSha', '222222222222',
        '-RepoSlug', 'Jasutinb/mapwa'
    )
    Assert-Condition ($resColl2.ExitCode -eq 0) 'Publishing colliding feature/ui-hud should succeed.' $resColl2.Output

    $devFolders = @(Get-ChildItem -LiteralPath (Join-Path $pagesDir 'dev') -Directory)
    Assert-Condition ($devFolders.Count -eq 3) "Expected 3 isolated preview folders, found $($devFolders.Count)."
    $rootHtml = Get-Content -LiteralPath (Join-Path $pagesDir 'index.html') -Raw
    Assert-Condition ($rootHtml -match 'feature/class-whiteboards' -and $rootHtml -match 'feature/ui/hud' -and $rootHtml -match 'feature/ui-hud') 'Root index.html must list all 3 active branches.' @($rootHtml)
    Write-Host 'PASS: Colliding branch names receive distinct slugs without overwriting each other'
    $passedCount++

    # 7. Delete removes only the matching branch and is idempotent on repeat delete
    $resDel = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Delete',
        '-PagesRoot', $pagesDir,
        '-Branch', 'feature/ui-hud',
        '-RepoSlug', 'Jasutinb/mapwa'
    )
    Assert-Condition ($resDel.ExitCode -eq 0) 'Deleting feature/ui-hud should succeed.' $resDel.Output
    Assert-Condition ([bool]($resDel.Output -match '^MAPWA_DEV_PAGES_CHANGED=true$')) 'First delete should report changed=true.' $resDel.Output
    Assert-Condition (Test-Path -LiteralPath (Join-Path $pagesDir 'dev/ui-hud/index.html')) 'feature/ui/hud directory must remain intact when feature/ui-hud is deleted.'
    $rootHtmlAfter = Get-Content -LiteralPath (Join-Path $pagesDir 'index.html') -Raw
    Assert-Condition (($rootHtmlAfter -match 'feature/ui/hud') -and ($rootHtmlAfter -notmatch 'feature/ui-hud')) 'Root index.html should remove deleted branch and keep remaining ones.' @($rootHtmlAfter)

    $resDelAgain = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Delete',
        '-PagesRoot', $pagesDir,
        '-Branch', 'feature/ui-hud',
        '-RepoSlug', 'Jasutinb/mapwa'
    )
    Assert-Condition ($resDelAgain.ExitCode -eq 0) 'Repeat delete should exit 0.' $resDelAgain.Output
    Assert-Condition ([bool]($resDelAgain.Output -match '^MAPWA_DEV_PAGES_CHANGED=false$')) 'Repeat delete should report changed=false.' $resDelAgain.Output
    Write-Host 'PASS: Branch deletion cleans up only the matching preview and skips no-op repeats'
    $passedCount++

    # 8. Invalid branch names and incomplete Web exports fail cleanly
    $resBadBranch = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Publish',
        '-PagesRoot', $pagesDir,
        '-Branch', 'staging',
        '-SourceDir', $webSrcDir
    )
    Assert-Condition ($resBadBranch.ExitCode -ne 0) 'Non-feature/* branch must be rejected.' $resBadBranch.Output

    $resIncomplete = Invoke-ScriptProcess $pagesScriptPath @(
        '-Action', 'Publish',
        '-PagesRoot', $pagesDir,
        '-Branch', 'feature/broken-export',
        '-SourceDir', $incompleteSrcDir
    )
    Assert-Condition ($resIncomplete.ExitCode -ne 0) 'Incomplete Web export directory must be rejected.' $resIncomplete.Output
    Write-Host 'PASS: Non-feature branches and incomplete Web exports fail with nonzero exit codes'
    $passedCount++
} finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force
    }
}

Write-Host "Deployment checks: $passedCount passed"
exit 0
