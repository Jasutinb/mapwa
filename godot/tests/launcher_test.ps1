# Exercise the real launcher at its process boundary without starting Godot.
$ErrorActionPreference = 'Stop'
$launcherPath = Join-Path $PSScriptRoot '../../run-godot.ps1'
$shellPath = (Get-Process -Id $PID).Path
$probeDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../build'))
New-Item -ItemType Directory -Path $probeDirectory -Force | Out-Null
$probeId = [guid]::NewGuid()
$probePath = Join-Path $probeDirectory "launcher-probe-$probeId.ps1"
$exportProbeDir = Join-Path $probeDirectory "launcher-export-$probeId"
$exportProbeZip = "$exportProbeDir.zip"
$successfulImport = "if (`$args -contains '--editor') { exit 0 }`n"

function Invoke-LauncherCase([string[]]$LauncherArgs) {
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = @(& $shellPath -NoProfile -File $launcherPath @LauncherArgs -GodotPath $probePath 2>&1 | ForEach-Object { "$_" })
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousPreference
    }
    return @{
        Output = $output
        ExitCode = $exitCode
    }
}

$cases = @(
    @{
        Name = 'Completed sequential checks succeed'
        Args = @('-Check', '-Jobs', '1')
        Code = $successfulImport + "Write-Output 'MAPWA_TEST_RESULT: PASS (1 checks)'; exit 0"
        ExitCode = 0
    },
    @{
        Name = 'Completed parallel checks succeed'
        Args = @('-Check', '-Jobs', '4')
        Code = $successfulImport + "Write-Output 'MAPWA_TEST_RESULT: PASS (1 checks)'; exit 0"
        ExitCode = 0
    },
    @{
        Name = 'Nonzero test status is preserved in sequential mode'
        Args = @('-Check', '-Jobs', '1')
        Code = $successfulImport + "Write-Output 'Failed gameplay assertion'; exit 7"
        ExitCode = 7
    },
    @{
        Name = 'Nonzero test status is preserved in parallel mode'
        Args = @('-Check', '-Jobs', '4')
        Code = $successfulImport + "if (`$args -contains 'res://tests/test_day_routes.gd') { Write-Output 'Failed gameplay assertion'; exit 7 }; Write-Output 'MAPWA_TEST_RESULT: PASS (1 checks)'; exit 0"
        ExitCode = 7
    },
    @{
        Name = 'Script errors fail even with a success marker'
        Args = @('-Check', '-Jobs', '4')
        Code = $successfulImport + "Write-Output 'SCRIPT ERROR: simulated runtime error'; Write-Output 'MAPWA_TEST_RESULT: PASS (1 checks)'; exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Incomplete runs cannot pass'
        Args = @('-Check', '-Jobs', '4')
        Code = $successfulImport + "Write-Output 'Some checks ran'; exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Import errors stop the check command'
        Args = @('-Check', '-Jobs', '4')
        Code = "Write-Output 'ERROR: simulated import failure'; exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Web export succeeds and archives required artifacts'
        Args = @('-ExportWeb', '-ExportDir', $exportProbeDir)
        Code = $successfulImport + @"
`$outIndex = `$args[-1]
`$outDir = Split-Path -Parent `$outIndex
foreach (`$name in @('index.html', 'index.js', 'index.wasm', 'index.pck')) {
    Set-Content -LiteralPath (Join-Path `$outDir `$name) -Value 'stub'
}
exit 0
"@
        ExitCode = 0
        VerifyZip = $true
    },
    @{
        Name = 'Web export fails when required artifacts are missing'
        Args = @('-ExportWeb', '-ExportDir', $exportProbeDir)
        Code = $successfulImport + "exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Web export fails on engine error even with exit 0'
        Args = @('-ExportWeb', '-ExportDir', $exportProbeDir)
        Code = $successfulImport + "Write-Output 'ERROR: missing export template'; exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Web E2E test runner fails cleanly when Web export is missing'
        Args = @('-TestWeb', '-ExportDir', $exportProbeDir)
        Code = $successfulImport + "exit 0"
        ExitCode = 1
    }
)

try {
    foreach ($case in $cases) {
        Set-Content -LiteralPath $probePath -Value $case.Code
        $result = Invoke-LauncherCase $case.Args
        if ($result.ExitCode -ne $case.ExitCode) {
            throw "$($case.Name): expected exit $($case.ExitCode), got $($result.ExitCode). Output: $($result.Output -join [Environment]::NewLine)"
        }
        if ($case.VerifyZip -and (-not (Test-Path -LiteralPath $exportProbeZip) -or (Get-Item -LiteralPath $exportProbeZip).Length -le 0)) {
            throw "$($case.Name): expected archive at $exportProbeZip"
        }
        Write-Host "PASS: $($case.Name)"
    }
} finally {
    if (Test-Path -LiteralPath $probePath) {
        Remove-Item -LiteralPath $probePath -Force
    }
    if (Test-Path -LiteralPath $exportProbeDir) {
        Remove-Item -LiteralPath $exportProbeDir -Recurse -Force
    }
    if (Test-Path -LiteralPath $exportProbeZip) {
        Remove-Item -LiteralPath $exportProbeZip -Force
    }
}
Write-Host "Launcher checks: $($cases.Count) passed"
exit 0
