$ErrorActionPreference = "Stop"

$projectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $projectRoot

Write-Host "=== Skrip Rilis BukuKampus ===" -ForegroundColor Cyan

# 1. Pastikan android/key.properties tersedia
$keyProps = Join-Path $projectRoot "android\key.properties"
if (-not (Test-Path $keyProps)) {
    Write-Error "Berkas android\key.properties tidak ditemukan. Siapkan upload keystore dan key.properties terlebih dahulu."
    exit 1
}

# 2. Quality Gate: flutter analyze
Write-Host "`n[1/4] Menjalankan flutter analyze..." -ForegroundColor Yellow
flutter analyze
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 3. Quality Gate: flutter test
Write-Host "`n[2/4] Menjalankan flutter test..." -ForegroundColor Yellow
flutter test
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 4. Build APK Release
Write-Host "`n[3/4] Membangun app-release.apk..." -ForegroundColor Yellow
flutter build apk --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 5. Build AAB Release
Write-Host "`n[4/4] Membangun app-release.aab..." -ForegroundColor Yellow
flutter build appbundle --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 6. Tampilkan lokasi dan ukuran berkas rilis
$apkPath = Join-Path $projectRoot "build\app\outputs\flutter-apk\app-release.apk"
$aabPath = Join-Path $projectRoot "build\app\outputs\bundle\release\app-release.aab"

Write-Host "`n=== Hasil Build Rilis ===" -ForegroundColor Green
if (Test-Path $apkPath) {
    $apkSize = [math]::Round((Get-Item $apkPath).Length / 1MB, 2)
    Write-Host "APK Release : $apkPath ($apkSize MB)"
}
if (Test-Path $aabPath) {
    $aabSize = [math]::Round((Get-Item $aabPath).Length / 1MB, 2)
    Write-Host "AAB Release : $aabPath ($aabSize MB)"
}
