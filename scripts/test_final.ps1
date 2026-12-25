param(
    [switch]$SkipBuild,
    [string]$FlutterPath,
    [string]$ReportPath
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

if ([string]::IsNullOrWhiteSpace($ReportPath)) {
    $ReportPath = Join-Path $repositoryRoot 'hasil_test_final.txt'
}
elseif (-not [System.IO.Path]::IsPathRooted($ReportPath)) {
    $ReportPath = Join-Path $repositoryRoot $ReportPath
}
$script:reportPath = $ReportPath
$script:reportLines = New-Object 'System.Collections.Generic.List[string]'
$script:results = New-Object 'System.Collections.Generic.List[object]'

function Save-Report {
    $script:reportLines.ToArray() |
        Set-Content -LiteralPath $script:reportPath -Encoding UTF8
}

function Invoke-FlutterCheck {
    param(
        [string]$Name,
        [string[]]$Arguments
    )

    $commandText = "flutter $($Arguments -join ' ')"
    Write-Host "`n== $Name =="
    Write-Host "> $commandText"
    $script:reportLines.Add('')
    $script:reportLines.Add("== $Name ==")
    $script:reportLines.Add("> $commandText")
    Save-Report

    & $script:flutterExePath @Arguments 2>&1 | ForEach-Object {
        $line = $_.ToString()
        Write-Host $line
        $script:reportLines.Add($line)
    }
    $exitCode = $LASTEXITCODE
    $status = if ($exitCode -eq 0) { 'LULUS' } else { "GAGAL (exit code $exitCode)" }

    $script:results.Add([pscustomobject]@{
        Name = $Name
        Command = $commandText
        ExitCode = $exitCode
        Status = $status
    })
    $script:reportLines.Add("Status: $status")
    Save-Report
}

$script:reportLines.Add('LAPORAN PENGUJIAN FINAL FLUTTER')
$script:reportLines.Add('================================')
$script:reportLines.Add("Waktu mulai: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')")
$script:reportLines.Add("Direktori proyek: $repositoryRoot")
Save-Report

if ([string]::IsNullOrWhiteSpace($FlutterPath)) {
    $flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
    if ($null -ne $flutterCommand) {
        $FlutterPath = $flutterCommand.Source
    }
}

if ([string]::IsNullOrWhiteSpace($FlutterPath) -and
    -not [string]::IsNullOrWhiteSpace($env:FLUTTER_ROOT)) {
    $environmentFlutter = Join-Path $env:FLUTTER_ROOT 'bin\flutter.bat'
    if (Test-Path -LiteralPath $environmentFlutter) {
        $FlutterPath = $environmentFlutter
    }
}

if ([string]::IsNullOrWhiteSpace($FlutterPath)) {
    $sdkParent = Split-Path $repositoryRoot -Parent
    $sdkCandidates = Get-ChildItem -LiteralPath $sdkParent -Directory `
        -Filter 'flutter_windows_*' -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending
    foreach ($sdkCandidate in $sdkCandidates) {
        $candidateFlutter = Join-Path $sdkCandidate.FullName 'flutter\bin\flutter.bat'
        if (Test-Path -LiteralPath $candidateFlutter) {
            $FlutterPath = $candidateFlutter
            break
        }
    }
}

if ([string]::IsNullOrWhiteSpace($FlutterPath) -or
    -not (Test-Path -LiteralPath $FlutterPath -PathType Leaf)) {
    $message = 'Flutter tidak ditemukan. Tambahkan flutter\bin ke PATH, atur FLUTTER_ROOT, atau gunakan -FlutterPath.'
    $script:reportLines.Add('')
    $script:reportLines.Add("Status: TIDAK DAPAT DIJALANKAN - $message")
    Save-Report
    throw $message
}

$script:flutterExePath = (Resolve-Path -LiteralPath $FlutterPath).Path
$script:reportLines.Add("Flutter executable: $script:flutterExePath")
Save-Report

Push-Location $repositoryRoot
try {
    Invoke-FlutterCheck -Name 'Analisis statis seluruh proyek' -Arguments @(
        'analyze',
        '--no-pub'
    )
    Invoke-FlutterCheck -Name 'Semua unit dan widget test' -Arguments @(
        'test',
        '--no-pub',
        '--reporter',
        'expanded'
    )

    if ($SkipBuild) {
        $script:reportLines.Add('')
        $script:reportLines.Add('== Release web build ==')
        $script:reportLines.Add('Status: DILEWATI (-SkipBuild digunakan)')
        Save-Report
    }
    else {
        Invoke-FlutterCheck -Name 'Release web build' -Arguments @(
            'build',
            'web',
            '--release',
            '--no-pub',
            '--no-wasm-dry-run'
        )
    }
}
finally {
    Pop-Location
}

$failedChecks = @($script:results | Where-Object { $_.ExitCode -ne 0 })
$overallStatus = if ($failedChecks.Count -eq 0) { 'LULUS' } else { 'ADA PEMERIKSAAN GAGAL' }
$script:reportLines.Add('')
$script:reportLines.Add('== RINGKASAN ==')
foreach ($result in $script:results) {
    $script:reportLines.Add("$($result.Name): $($result.Status)")
}
if ($SkipBuild) {
    $script:reportLines.Add('Release web build: DILEWATI')
}
$script:reportLines.Add("Hasil akhir: $overallStatus")
$script:reportLines.Add("Waktu selesai: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')")
Save-Report

Write-Host "`nHasil akhir: $overallStatus"
Write-Host "Laporan: $script:reportPath"
if ($failedChecks.Count -gt 0) {
    exit 1
}
