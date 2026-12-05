# Exercise the real launcher at its process boundary without starting Godot.
$ErrorActionPreference = 'Stop'
$launcherPath = Join-Path $PSScriptRoot '../../run-godot.ps1'
$shellPath = (Get-Process -Id $PID).Path
$probeDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../build'))
New-Item -ItemType Directory -Path $probeDirectory -Force | Out-Null
$probePath = Join-Path $probeDirectory ('launcher-probe-' + [guid]::NewGuid() + '.ps1')
$successfulImport = "if (`$args -contains '--editor') { exit 0 }`n"
$cases = @(
    @{
        Name = 'Completed checks succeed'
        Code = $successfulImport + "Write-Output 'MAPWA_TEST_RESULT: PASS (1 checks)'; exit 0"
        ExitCode = 0
    },
    @{
        Name = 'Nonzero test status is preserved'
        Code = $successfulImport + "Write-Output 'Failed gameplay assertion'; exit 7"
        ExitCode = 7
    },
    @{
        Name = 'Script errors fail even with a success marker'
        Code = $successfulImport + "Write-Output 'SCRIPT ERROR: simulated runtime error'; Write-Output 'MAPWA_TEST_RESULT: PASS (1 checks)'; exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Incomplete runs cannot pass'
        Code = $successfulImport + "Write-Output 'Some checks ran'; exit 0"
        ExitCode = 1
    },
    @{
        Name = 'Import errors stop the check command'
        Code = "Write-Output 'ERROR: simulated import failure'; exit 0"
        ExitCode = 1
    }
)

try {
    foreach ($case in $cases) {
        Set-Content -LiteralPath $probePath -Value $case.Code
        $output = @(& $shellPath -NoProfile -File $launcherPath -Check -GodotPath $probePath 2>&1)
        $actualExitCode = $LASTEXITCODE
        if ($actualExitCode -ne $case.ExitCode) {
            throw "$($case.Name): expected exit $($case.ExitCode), got $actualExitCode. Output: $($output -join [Environment]::NewLine)"
        }
        Write-Host "PASS: $($case.Name)"
    }
} finally {
    if (Test-Path -LiteralPath $probePath) {
        Remove-Item -LiteralPath $probePath
    }
}
Write-Host 'Launcher checks: 5 passed'
