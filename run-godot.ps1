param(
    [switch]$Editor,
    [switch]$Check,
    [string]$GodotPath
)

$ErrorActionPreference = 'Stop'
$knownEnvironmentWarnings = @(
    'Failed to read the root certificate store',
    'Failed to open ''user://logs/',
    'Failed to open log file for writing'
)
function Test-GodotErrors($output) {
    foreach ($line in $output) {
        if ($line -notmatch '^(SCRIPT )?ERROR:') { continue }
        $known = $false
        foreach ($warning in $knownEnvironmentWarnings) {
            if ($line -like "*$warning*") { $known = $true; break }
        }
        if (-not $known) { return $true }
    }
    return $false
}
$projectPath = Join-Path $PSScriptRoot 'godot'
if (-not $GodotPath) {
    $portable = Get-ChildItem -Path (Join-Path $PSScriptRoot '.tools/godot') -Filter 'Godot_v4*_console.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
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

if ($Check) {
    $importOutput = @(& $GodotPath --headless --path $projectPath --editor --import --quit 2>&1)
    $importExitCode = $LASTEXITCODE
    $importOutput | ForEach-Object { Write-Host $_ }
    if ($importExitCode -ne 0) { exit $importExitCode }
    if (Test-GodotErrors $importOutput) { exit 1 }

    # A script error can stop a coroutine without making Godot exit. Bound each
    # isolated suite and require its completion marker, rather than trusting exit
    # code alone.
    $testScripts = @(
        'tests/test_movement_pc.gd',
        'tests/test_movement_touch.gd',
        'tests/test_world_traversal.gd',
        'tests/test_campus_routes.gd',
        'tests/test_interactions.gd',
        'tests/test_scene_composition.gd',
        'tests/test_day_pc.gd',
        'tests/test_day_touch.gd',
        'tests/test_day_routes.gd',
        'tests/test_inventory_model.gd',
        'tests/test_inventory_pc.gd',
        'tests/test_inventory_touch.gd',
        'tests/test_admission_pc.gd',
        'tests/test_admission_touch.gd',
        'tests/test_campus_entry_points.gd',
        'tests/test_intramuros_model.gd',
        'tests/test_intramuros_pc.gd',
        'tests/test_intramuros_touch.gd',
        'tests/test_classroom_model.gd',
        'tests/test_classroom_pc.gd',
        'tests/test_classroom_touch.gd',
        'tests/test_equipment_model.gd',
        'tests/test_equipment_pc.gd',
        'tests/test_equipment_touch.gd',
        'tests/test_pause_pc.gd',
        'tests/test_pause_touch.gd'
    )
    foreach ($testScript in $testScripts) {
        Write-Host "Running Godot suite: $testScript"
        $testOutput = @(& $GodotPath --headless --path $projectPath --max-fps 60 --quit-after 7200 --script ("res://" + $testScript) 2>&1)
        $testExitCode = $LASTEXITCODE
        $testOutput | ForEach-Object { Write-Host $_ }
        if ($testExitCode -ne 0) { exit $testExitCode }
        if (Test-GodotErrors $testOutput) { exit 1 }
        if (-not ($testOutput -match '^MAPWA_TEST_RESULT: PASS \([1-9][0-9]* checks\)$')) {
            Write-Error "Godot exited without completing the gameplay checks in $testScript."
            exit 1
        }
    }
    exit 0
} elseif ($Editor) {
    & $GodotPath --path $projectPath --editor
} else {
    & $GodotPath --path $projectPath
}
exit $LASTEXITCODE
