# Runs Margly Partner App connected to LIVE Supabase using apps\margly_partner\.env
$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$AppDir = Join-Path $RepoRoot "apps\margly_partner"
$EnvFile = Join-Path $AppDir ".env"

if (-not (Test-Path $EnvFile)) {
    throw "Missing $EnvFile"
}

$Defines = @()
Get-Content $EnvFile | Where-Object { $_ -match "=" -and $_ -notmatch "^\s*#" } | ForEach-Object {
    $p = $_ -split "=", 2
    $k = $p[0].Trim()
    $v = $p[1].Trim()
    if ($k -and $v) { $Defines += "--dart-define=$k=$v" }
}

Push-Location $AppDir
try {
    flutter run @Defines @args
} finally {
    Pop-Location
}
