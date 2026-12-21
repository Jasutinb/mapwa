param(
    [switch]$Editor,
    [switch]$Check,
    [switch]$ExportWeb,
    [switch]$TestWeb,
    [string]$ExportDir,
    [string]$GodotPath,
    [int]$Jobs = 0
)

$ErrorActionPreference = 'Stop'
$knownEnvironmentWarnings = @(
    'Failed to read the root certificate store',
    'Failed to open ''user://logs/',
    'Failed to open log file for writing'
)

function Test-GodotErrors($output) {
    foreach ($line in $output) {
        $text = "$line"
        if ($text -notmatch '^(SCRIPT )?ERROR:') { continue }
        $known = $false
        foreach ($warning in $knownEnvironmentWarnings) {
            if ($text -like "*$warning*") { $known = $true; break }
        }
        if (-not $known) { return $true }
    }
    return $false
}

function Invoke-GodotCaptured([string[]]$Arguments, [switch]$SuppressOutput) {
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = @(& $GodotPath @Arguments 2>&1 | ForEach-Object { "$_" })
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousPreference
    }
    if (-not $SuppressOutput) {
        $output | ForEach-Object { Write-Host $_ }
    }
    return @{
        Output = $output
        ExitCode = $exitCode
    }
}

function Test-SuiteResult([string]$TestScript, $Result) {
    Write-Host "Running Godot suite: $TestScript"
    $Result.Output | ForEach-Object { Write-Host $_ }
    if ($Result.ExitCode -ne 0) { return $Result.ExitCode }
    if (Test-GodotErrors $Result.Output) { return 1 }
    if (-not ($Result.Output -match '^MAPWA_TEST_RESULT: PASS \([1-9][0-9]* checks\)$')) {
        Write-Error "Godot exited without completing the gameplay checks in $TestScript."
        return 1
    }
    return 0
}

$projectPath = Join-Path $PSScriptRoot 'godot'
if ($TestWeb) {
    $webDir = if ($ExportDir) { [IO.Path]::GetFullPath($ExportDir) } else { Join-Path $projectPath 'build/web' }
    $webIndex = Join-Path $webDir 'index.html'
    if (-not (Test-Path -LiteralPath $webIndex)) {
        Write-Error "Missing Web export at $webIndex. Run ./run-godot.ps1 -ExportWeb first."
        exit 1
    }
    $webTestsDir = Join-Path $projectPath 'tests/web'
    if (-not (Test-Path -LiteralPath (Join-Path $webTestsDir 'node_modules/@playwright/test'))) {
        Write-Error "Playwright dependencies are not installed in $webTestsDir. Run 'npm ci' and 'npx playwright install chromium' in godot/tests/web."
        exit 1
    }
    $previousWebDir = $env:MAPWA_WEB_DIR
    $env:MAPWA_WEB_DIR = $webDir
    Push-Location $webTestsDir
    try {
        & npx playwright test
        $webExitCode = $LASTEXITCODE
    } finally {
        Pop-Location
        if ($null -eq $previousWebDir) {
            Remove-Item Env:MAPWA_WEB_DIR -ErrorAction SilentlyContinue
        } else {
            $env:MAPWA_WEB_DIR = $previousWebDir
        }
    }
    exit $webExitCode
}
if (-not $GodotPath) {
    $portableFilter = if ($IsLinux -or $IsMacOS) { 'Godot_v4*_linux*' } else { 'Godot_v4*_console.exe' }
    $portable = Get-ChildItem -Path (Join-Path $PSScriptRoot '.tools/godot') -Filter $portableFilter -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '*.zip' } | Select-Object -First 1
    if ($portable) {
        $GodotPath = $portable.FullName
    } else {
        $installed = Get-Command godot, godot4 -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($installed) { $GodotPath = $installed.Source }
    }
}
if (-not $GodotPath) {
    throw 'Godot 4 is required. Download the standard Windows build from https://godotengine.org/download/windows/ and pass -GodotPath <path-to-exe>.'
}

function Invoke-GodotImport {
    $importResult = Invoke-GodotCaptured @('--headless', '--path', $projectPath, '--editor', '--import', '--quit')
    if ($importResult.ExitCode -ne 0) { exit $importResult.ExitCode }
    if (Test-GodotErrors $importResult.Output) { exit 1 }
}

if ($Check) {
    Invoke-GodotImport

    # A script error can stop a coroutine without making Godot exit. Bound each
    # isolated suite and require its completion marker, rather than trusting exit
    # code alone. Ordered roughly longest-first to minimize parallel tail latency.
    $testScripts = @(
        'tests/test_home_life_pc.gd',
        'tests/test_home_life_touch.gd',
        'tests/test_world_actions_pc.gd',
        'tests/test_world_actions_touch.gd',
        'tests/test_mom_dialogue_model.gd',
        'tests/test_intramuros_pc.gd',
        'tests/test_intramuros_touch.gd',
        'tests/test_day_routes.gd',
        'tests/test_admission_pc.gd',
        'tests/test_admission_touch.gd',
        'tests/test_classroom_pc.gd',
        'tests/test_classroom_touch.gd',
        'tests/test_campus_rooms_pc.gd',
        'tests/test_campus_rooms_touch.gd',
        'tests/test_academics_pc.gd',
        'tests/test_academics_touch.gd',
        'tests/test_cafeteria_pc.gd',
        'tests/test_cafeteria_touch.gd',
        'tests/test_quests_pc.gd',
        'tests/test_quests_touch.gd',
        'tests/test_planner_pc.gd',
        'tests/test_planner_touch.gd',
        'tests/test_whiteboard_pc.gd',
        'tests/test_whiteboard_touch.gd',
        'tests/test_campus_routes.gd',
        'tests/test_campus_rooms_geometry.gd',
        'tests/test_equipment_pc.gd',
        'tests/test_equipment_touch.gd',
        'tests/test_campus_entry_points.gd',
        'tests/test_day_pc.gd',
        'tests/test_day_touch.gd',
        'tests/test_inventory_pc.gd',
        'tests/test_inventory_touch.gd',
        'tests/test_world_traversal.gd',
        'tests/test_pause_pc.gd',
        'tests/test_pause_touch.gd',
        'tests/test_movement_pc.gd',
        'tests/test_movement_touch.gd',
        'tests/test_interactions.gd',
        'tests/test_scene_composition.gd',
        'tests/test_planner_ui.gd',
        'tests/test_whiteboard_ui.gd',
        'tests/test_whiteboard_model.gd',
        'tests/test_academics_model.gd',
        'tests/test_quests_model.gd',
        'tests/test_student_stats_model.gd',
        'tests/test_intramuros_model.gd',
        'tests/test_classroom_model.gd',
        'tests/test_equipment_model.gd',
        'tests/test_inventory_model.gd'
    )

    $workerCount = if ($Jobs -gt 0) { $Jobs } else { [Math]::Min([Math]::Max([Environment]::ProcessorCount, 1), 4) }
    $workerCount = [Math]::Min($workerCount, $testScripts.Count)

    if ($workerCount -le 1) {
        foreach ($testScript in $testScripts) {
            $testResult = Invoke-GodotCaptured @('--headless', '--path', $projectPath, '--max-fps', '60', '--quit-after', '7200', '--script', ('res://' + $testScript)) -SuppressOutput
            $suiteStatus = Test-SuiteResult $testScript $testResult
            if ($suiteStatus -ne 0) { exit $suiteStatus }
        }
        exit 0
    }

    Write-Host "Running $($testScripts.Count) Godot suites with $workerCount parallel workers..."
    $pool = [runspacefactory]::CreateRunspacePool(1, $workerCount)
    $pool.Open()
    $workerScript = {
        param([string]$ExePath, [string]$ProjectDir, [string]$SuiteScript)
        $ErrorActionPreference = 'Continue'
        $argsList = @('--headless', '--path', $ProjectDir, '--max-fps', '60', '--quit-after', '7200', '--script', ('res://' + $SuiteScript))
        $output = @(& $ExePath @argsList 2>&1 | ForEach-Object { "$_" })
        $exitCode = $LASTEXITCODE
        return @{
            Output = $output
            ExitCode = $exitCode
        }
    }

    $queue = [System.Collections.Generic.Queue[string]]::new()
    foreach ($testScript in $testScripts) { $queue.Enqueue($testScript) }
    $active = [System.Collections.Generic.List[hashtable]]::new()
    $failureExitCode = 0

    try {
        while (($queue.Count -gt 0 -and $failureExitCode -eq 0) -or $active.Count -gt 0) {
            while ($failureExitCode -eq 0 -and $queue.Count -gt 0 -and $active.Count -lt $workerCount) {
                $nextScript = $queue.Dequeue()
                $ps = [powershell]::Create()
                $ps.RunspacePool = $pool
                $null = $ps.AddScript($workerScript).AddArgument($GodotPath).AddArgument($projectPath).AddArgument($nextScript)
                $handle = $ps.BeginInvoke()
                $active.Add(@{
                    Script = $nextScript
                    PowerShell = $ps
                    Handle = $handle
                })
            }

            $completedAny = $false
            for ($i = $active.Count - 1; $i -ge 0; $i--) {
                $item = $active[$i]
                if (-not $item.Handle.IsCompleted) { continue }
                $completedAny = $true
                try {
                    $invokeResult = $item.PowerShell.EndInvoke($item.Handle)
                    $suiteResult = if ($invokeResult.Count -gt 0) { $invokeResult[0] } else { @{ Output = @(); ExitCode = 1 } }
                } catch {
                    $suiteResult = @{ Output = @("$_"); ExitCode = 1 }
                } finally {
                    $item.PowerShell.Dispose()
                    $active.RemoveAt($i)
                }

                $suiteStatus = Test-SuiteResult $item.Script $suiteResult
                if ($suiteStatus -ne 0 -and $failureExitCode -eq 0) {
                    $failureExitCode = $suiteStatus
                }
            }

            if (-not $completedAny -and $active.Count -gt 0) {
                Start-Sleep -Milliseconds 100
            }
        }
    } finally {
        foreach ($item in $active) {
            try { $item.PowerShell.Stop() } catch {}
            $item.PowerShell.Dispose()
        }
        $pool.Close()
        $pool.Dispose()
    }

    exit $failureExitCode
} elseif ($ExportWeb) {
    $presetsPath = Join-Path $projectPath 'export_presets.cfg'
    if (-not (Test-Path -LiteralPath $presetsPath)) {
        Write-Error "Missing export presets at $presetsPath."
        exit 1
    }

    $buildRoot = [IO.Path]::GetFullPath((Join-Path $projectPath 'build'))
    $webOutDir = if ($ExportDir) { [IO.Path]::GetFullPath($ExportDir) } else { Join-Path $buildRoot 'web' }
    if (-not $webOutDir.StartsWith($buildRoot, [StringComparison]::OrdinalIgnoreCase)) {
        Write-Error "Refusing to clean export directory outside godot/build: $webOutDir"
        exit 1
    }
    $webZipPath = if ($ExportDir) { "$webOutDir.zip" } else { Join-Path $buildRoot 'mapwa-web.zip' }

    if (Test-Path -LiteralPath $webOutDir) {
        Remove-Item -LiteralPath $webOutDir -Recurse -Force
    }
    if (Test-Path -LiteralPath $webZipPath) {
        Remove-Item -LiteralPath $webZipPath -Force
    }
    New-Item -ItemType Directory -Path $webOutDir -Force | Out-Null

    Invoke-GodotImport

    $exportTarget = Join-Path $webOutDir 'index.html'
    Write-Host "Exporting Godot Web build to $exportTarget"
    $exportResult = Invoke-GodotCaptured @('--headless', '--path', $projectPath, '--export-release', 'Web', $exportTarget)
    if ($exportResult.ExitCode -ne 0) { exit $exportResult.ExitCode }
    if (Test-GodotErrors $exportResult.Output) { exit 1 }

    $requiredFiles = @('index.html', 'index.js', 'index.wasm', 'index.pck')
    foreach ($fileName in $requiredFiles) {
        $artifactPath = Join-Path $webOutDir $fileName
        if (-not (Test-Path -LiteralPath $artifactPath) -or (Get-Item -LiteralPath $artifactPath).Length -le 0) {
            Write-Error "Web export is missing required non-empty artifact: $artifactPath"
            exit 1
        }
    }

    $previousProgress = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
        Compress-Archive -Path (Join-Path $webOutDir '*') -DestinationPath $webZipPath -Force
    } finally {
        $ProgressPreference = $previousProgress
    }
    if (-not (Test-Path -LiteralPath $webZipPath) -or (Get-Item -LiteralPath $webZipPath).Length -le 0) {
        Write-Error "Failed to create web export archive at $webZipPath"
        exit 1
    }

    Write-Host "Created web export archive: $webZipPath"
    exit 0
} elseif ($Editor) {
    & $GodotPath --path $projectPath --editor
} else {
    & $GodotPath --path $projectPath
}
exit $LASTEXITCODE
