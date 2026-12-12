# Creates the Android release keystore for autivo and writes android/key.properties.
#
#   powershell -ExecutionPolicy Bypass -File android\scripts\create-release-keystore.ps1
#
# The keystore is written OUTSIDE the repository (default: %USERPROFILE%\.android-keys\autivo)
# because losing it — or leaking it — is unrecoverable: it is the only thing that
# proves an update really comes from you.

param(
    [string]$StoreDir = (Join-Path $env:USERPROFILE ".android-keys\autivo"),
    [string]$Alias = "autivo",
    [string]$DName = "CN=autivo, OU=autivo, O=autivo, L=Unknown, ST=Unknown, C=TN",
    [int]$ValidityDays = 10000
)

$ErrorActionPreference = "Stop"

# keytool ships with Android Studio's bundled JBR.
$candidates = @(
    "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe",
    "C:\Program Files\Android\Android Studio\jre\bin\keytool.exe"
)
$keytool = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $keytool) {
    $onPath = Get-Command keytool -ErrorAction SilentlyContinue
    if ($onPath) { $keytool = $onPath.Source }
}
if (-not $keytool) {
    throw "keytool not found. Install Android Studio or a JDK and retry."
}

New-Item -ItemType Directory -Force -Path $StoreDir | Out-Null
$storeFile = Join-Path $StoreDir "release-key.jks"

if (Test-Path $storeFile) {
    throw "Refusing to overwrite an existing keystore at $storeFile. Delete it manually if you really mean to rotate the key."
}

# 32 chars from [A-Za-z0-9] ≈ 190 bits of entropy.
$chars = (48..57) + (65..90) + (97..122)
$password = -join (1..32 | ForEach-Object { [char]($chars | Get-Random) })

& $keytool -genkeypair -v `
    -keystore $storeFile -keyalg RSA -keysize 2048 `
    -validity $ValidityDays -alias $Alias `
    -storepass $password -keypass $password `
    -dname $DName | Out-Null

if ($LASTEXITCODE -ne 0) { throw "keytool failed with exit code $LASTEXITCODE" }

$properties = @"
# Release signing for autivo. Generated $(Get-Date -Format yyyy-MM-dd) — gitignored.
# Back up this file AND $storeFile together; without both you cannot ship updates.
storeFile=$storeFile
storePassword=$password
keyAlias=$Alias
keyPassword=$password
"@

$propertiesPath = Join-Path $PSScriptRoot "..\key.properties"
Set-Content -Path $propertiesPath -Value $properties -Encoding ascii

$fingerprint = (& $keytool -list -v -keystore $storeFile -storepass $password -alias $Alias |
    Select-String "SHA256:" | Select-Object -First 1).ToString().Trim()

Write-Host ""
Write-Host "Keystore : $storeFile" -ForegroundColor Green
Write-Host "Properties: $propertiesPath" -ForegroundColor Green
Write-Host "Password : $password" -ForegroundColor Yellow
Write-Host "Fingerprint: $fingerprint"
Write-Host ""
Write-Host "Record the password somewhere safe (password manager), then delete it from this terminal scrollback." -ForegroundColor Yellow
