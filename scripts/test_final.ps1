param(
    [switch]$SkipBuild
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = Get-Command flutter -ErrorAction SilentlyContinue

if ($null -eq $flutter) {
    throw 'Flutter tidak ditemukan di PATH. Pasang Flutter SDK atau tambahkan flutter\bin ke PATH.'
}

Push-Location $repositoryRoot
try {
    Write-Host '== Flutter static analysis =='
    & $flutter.Source analyze
    if ($LASTEXITCODE -ne 0) {
        throw "flutter analyze gagal dengan exit code $LASTEXITCODE."
    }

    Write-Host "`n== Unit dan widget tests =="
    & $flutter.Source test --reporter expanded
    if ($LASTEXITCODE -ne 0) {
        throw "flutter test gagal dengan exit code $LASTEXITCODE."
    }

    if (-not $SkipBuild) {
        Write-Host "`n== Release web build =="
        & $flutter.Source build web --release
        if ($LASTEXITCODE -ne 0) {
            throw "flutter build web --release gagal dengan exit code $LASTEXITCODE."
        }
    }

    Write-Host "`nSemua pemeriksaan yang dipilih berhasil."
}
finally {
    Pop-Location
}
