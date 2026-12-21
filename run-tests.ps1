param(
    [string]$EnvFile = "01_Phase1_OWASP_crAPI/04_Postman_Collection/N5.2_crAPI_Local.postman_environment.json",
    [string]$UserPass = "TestPass123!",
    [string]$TargetUrl = "https://host.docker.internal:8443",
    [switch]$RunZap
)

$ErrorActionPreference = "Continue"
$ColDir = "01_Phase1_OWASP_crAPI/04_Postman_Collection"
$Today = Get-Date -Format "yyyy-MM-dd"
$ReportDir = "01_Phase1_OWASP_crAPI/06_Evidence_Masked/reports/$Today"
$ZapDir = (Resolve-Path "01_Phase1_OWASP_crAPI/05_ZAP_Scanning").Path
$TempEnv = Join-Path $ColDir ".runtime_env.tmp.json"

New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null
Copy-Item $EnvFile $TempEnv -Force

$Collections = @(
    "00_setup",
    "01_authentication",
    "02_authorization",
    "03_input_configuration"
)

$FailedSuites = @()

try {
    foreach ($name in $Collections) {
        $colPath = Join-Path $ColDir "$name.postman_collection.json"
        if (-not (Test-Path $colPath)) {
            Write-Error "Khong tim thay file collection: $colPath"
            exit 1
        }

        # Khoi phuc lai token_userA hop le sau khi 01_authentication lam het han/reset token
        if ($name -eq "02_authorization") {
            Write-Host "`n=== Refreshing Auth Tokens via 00_setup ===" -ForegroundColor DarkCyan
            newman run (Join-Path $ColDir "00_setup.postman_collection.json") `
                -e $TempEnv `
                --export-environment $TempEnv `
                --env-var "userA_password=$UserPass" `
                --env-var "userB_password=$UserPass" `
                --insecure `
                --working-dir $ColDir `
                --silent
        }

        Write-Host "`n=== Running Newman: $name ===" -ForegroundColor Cyan
        newman run $colPath `
            -e $TempEnv `
            --export-environment $TempEnv `
            --env-var "userA_password=$UserPass" `
            --env-var "userB_password=$UserPass" `
            --insecure `
            --working-dir $ColDir `
            -r "cli,htmlextra,junit" `
            --reporter-htmlextra-export "$ReportDir/$name-report.html" `
            --reporter-htmlextra-title "N14 crAPI Security Report - $name ($Today)" `
            --reporter-htmlextra-skipHeaders "Authorization,Cookie" `
            --reporter-junit-export "$ReportDir/$name-junit.xml"

        if ($LASTEXITCODE -ne 0) {
            $FailedSuites += $name
        }
    }

    # Tu dong che (mask) toan bo JWT va mat khau mau trong bao cao HTML/XML
    Get-ChildItem $ReportDir -Include *.html,*.xml -Recurse | ForEach-Object {
        $content = Get-Content $_.FullName -Raw -Encoding UTF8
        $masked = [regex]::Replace($content, 'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+', '[REDACTED_JWT]')
        $masked = $masked.Replace($UserPass, '[REDACTED_PASS]')
        Set-Content $_.FullName $masked -Encoding UTF8
    }

    if ($RunZap) {
        Write-Host "`n=== Running OWASP ZAP Baseline (Docker) ===" -ForegroundColor Yellow
        docker run --rm --add-host=host.docker.internal:host-gateway `
            -v "${ZapDir}:/zap/wrk:rw" `
            ghcr.io/zaproxy/zaproxy:stable zap-baseline.py `
            -t $TargetUrl `
            -r "N5.2_QA03_ZAP_Baseline_$Today.html" `
            -I
    }
}
finally {
    if (Test-Path $TempEnv) {
        Remove-Item $TempEnv -Force
    }
}

Write-Host "`n=== HOAN TAT ===" -ForegroundColor Green
Write-Host "Bao cao Newman HTML + JUnit (da mask JWT & Password): $ReportDir"
if ($FailedSuites.Count -gt 0) {
    Write-Host "Cac suite co assertion FAIL (xem chi tiet trong HTML): $($FailedSuites -join ', ')" -ForegroundColor Yellow
}
