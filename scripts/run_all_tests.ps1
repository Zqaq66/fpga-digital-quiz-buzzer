$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$vivadoBin = "D:\fpga\Xilinx\Vivado\2020.2\bin"
$xvlog = Join-Path $vivadoBin "xvlog.bat"
$xelab = Join-Path $vivadoBin "xelab.bat"
$xsim = Join-Path $vivadoBin "xsim.bat"

$rtlFiles = Get-ChildItem -LiteralPath (Join-Path $projectRoot "rtl") -Filter "*.v" |
    Sort-Object Name |
    ForEach-Object { $_.FullName }

$testFiles = @(
    (Join-Path $projectRoot "sim\tb_key_sync_debounce.v"),
    (Join-Path $projectRoot "sim\tb_tick_generator.v"),
    (Join-Path $projectRoot "sim\tb_keypad_scan.v"),
    (Join-Path $projectRoot "sim\tb_alert_generator.v"),
    (Join-Path $projectRoot "sim\tb_display_chain.v"),
    (Join-Path $projectRoot "sim\tb_top_quiz_buzzer.v")
)

Push-Location $projectRoot
try {
    & $xvlog -work work @rtlFiles @testFiles
    if ($LASTEXITCODE -ne 0) {
        throw "xvlog failed"
    }

    foreach ($test in @(
        "tb_key_sync_debounce",
        "tb_tick_generator",
        "tb_keypad_scan",
        "tb_alert_generator",
        "tb_display_chain",
        "tb_top_quiz_buzzer"
    )) {
        $snapshot = "${test}_sim"
        & $xelab -debug typical "work.$test" -s $snapshot
        if ($LASTEXITCODE -ne 0) {
            throw "xelab failed for $test"
        }

        $output = & $xsim $snapshot -R
        $output | ForEach-Object { Write-Output $_ }
        if (($output -join "`n") -notmatch "SIMULATION PASSED") {
            throw "Simulation failed for $test"
        }
    }
}
finally {
    Pop-Location
}
