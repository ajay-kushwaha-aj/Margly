# Builds hardened, obfuscated Margly release APKs with split debug symbols.
# Automatically reads client-safe keys from each app's .env file (never includes secret keys!).
# Usage: .\scripts\build_secure_release.ps1 -App both   (or driver | partner)
param(
    [ValidateSet("driver", "partner", "both")]
    [string]$App = "both"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Targets = @()
if ($App -eq "driver" -or $App -eq "both") { $Targets += "margly_driver" }
if ($App -eq "partner" -or $App -eq "both") { $Targets += "margly_partner" }

$AllowedKeys = @("SUPABASE_URL", "SUPABASE_PUBLISHABLE_KEY", "SUPABASE_ANON_KEY", "USE_MOCK_DATA", "GOOGLE_MAPS_API_KEY", "RAZORPAY_KEY_ID", "SENTRY_DSN")

foreach ($Target in $Targets) {
    $AppDir = Join-Path $RepoRoot "apps\$Target"
    $EnvFile = Join-Path $AppDir ".env"
    $SymbolsDir = Join-Path $RepoRoot "build\debug-info\$Target"
    New-Item -ItemType Directory -Force -Path $SymbolsDir | Out-Null

    $DartDefines = @()
    if (Test-Path $EnvFile) {
        Get-Content $EnvFile | Where-Object { $_ -match "=" -and $_ -notmatch "^\s*#" } | ForEach-Object {
            $p = $_ -split "=", 2
            $k = $p[0].Trim()
            $v = $p[1].Trim()
            if ($AllowedKeys -contains $k -and $v) {
                $DartDefines += "--dart-define=$k=$v"
            }
        }
    }

    Write-Host "==> Building obfuscated LIVE release APK for $Target ..." -ForegroundColor Cyan
    Push-Location $AppDir
    try {
        flutter build apk --release --obfuscate --split-debug-info="$SymbolsDir" @DartDefines
    } finally {
        Pop-Location
    }
}

Write-Host "Done. Debug symbols saved under build\debug-info (keep private for crash symbolication)." -ForegroundColor Green
