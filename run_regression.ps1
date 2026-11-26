$ErrorActionPreference = "Stop"

$iverilog = "C:\FOSSEE\eSim\library\bin\iverilog\bin\iverilog.exe"
$vvp = "C:\FOSSEE\eSim\library\bin\iverilog\bin\vvp.exe"

$rtlFiles = @(Get-ChildItem ".\rtl" -Filter "*.v" -File |
    ForEach-Object { $_.FullName })

$testbenches = @(Get-ChildItem ".\sim" -Filter "tb_*.v" -File)

$buildDir = ".\sim\regression_probe"
New-Item -ItemType Directory -Force $buildDir | Out-Null

$passed = 0
$failed = 0

Write-Host "`n========================================"
Write-Host " I2C VERILOG REGRESSION"
Write-Host "========================================"

foreach ($tb in $testbenches) {

    $name = $tb.BaseName
    $outputFile = Join-Path $buildDir "$name.vvp"
    $logFile = Join-Path $buildDir "$name.log"

    Write-Host "`nTesting $name ..."

    $compileOutput = & $iverilog -g2012 -o $outputFile @rtlFiles $tb.FullName 2>&1
    $compileCode = $LASTEXITCODE

    if ($compileCode -ne 0) {
        $compileOutput | Out-File $logFile
        Write-Host "FAIL: Compilation error" -ForegroundColor Red
        $failed++
        continue
    }

    $simOutput = & $vvp $outputFile 2>&1
    $simCode = $LASTEXITCODE

    $simText = ($simOutput | Out-String)
    $simText | Out-File $logFile

    $hasFailure = (
        $simText -match '(?im)\bFAIL\s*:' -or
        $simText -match '(?im)(TIMING ERRORS|TOTAL ERRORS)\s*:\s*[1-9]\d*' -or
        $simCode -ne 0
    )

    if ($hasFailure) {
        Write-Host "FAIL: $name" -ForegroundColor Red
        $failed++
    }
    else {
        Write-Host "PASS: $name" -ForegroundColor Green
        $passed++
    }
}

Write-Host "`n========================================"
Write-Host " REGRESSION SUMMARY"
Write-Host "========================================"
Write-Host "Total:  $($testbenches.Count)"
Write-Host "Passed: $passed"
Write-Host "Failed: $failed"
Write-Host "Logs:   $buildDir"

if ($failed -gt 0) {
    exit 1
}
else {
    exit 0
}
