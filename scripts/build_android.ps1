# Builds an Android release APK (arm64-v8a + armeabi-v7a).
# Switch gradle_build/use_gradle_build=true and export_format=1 in Project -> Export for Google Play (.aab).
# Usage: .\scripts\build_android.ps1

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$OutputDir = Join-Path $ProjectRoot "builds\android"
$OutputFile = Join-Path $OutputDir "Emberfall.apk"
$PresetName = "Android"

# Locate Godot 4 CLI binary (PATH first, then optional GODOT_BIN env var).
$GodotCmd = $null
if ($env:GODOT_BIN -and (Test-Path -LiteralPath $env:GODOT_BIN)) {
    $GodotCmd = $env:GODOT_BIN
} else {
    $Found = Get-Command godot, godot4, godot_console -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($Found) {
        $GodotCmd = $Found.Source
    }
}

if (-not $GodotCmd) {
    Write-Error "Godot 4 executable not found. Add 'godot' to PATH or set the GODOT_BIN environment variable to your Godot_v4.x_console.exe path."
    exit 1
}

# Check for installed Godot export templates.
$TemplatesRoot = Join-Path $env:APPDATA "Godot\export_templates"
if (-not (Test-Path -LiteralPath $TemplatesRoot) -or -not (Get-ChildItem -LiteralPath $TemplatesRoot -ErrorAction SilentlyContinue)) {
    Write-Error "Godot export templates not found in '$TemplatesRoot'. Install them via Editor -> Manage Export Templates -> Download and Install."
    exit 1
}

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
Write-Host "Exporting Emberfall ($PresetName) -> $OutputFile ..."

& $GodotCmd --headless --path $ProjectRoot --export-release $PresetName $OutputFile
if ($LASTEXITCODE -ne 0) {
    Write-Error "Android export failed with exit code $LASTEXITCODE. Ensure OpenJDK 17, Android SDK, and Keystore paths are configured in Editor -> Editor Settings -> Export -> Android."
    exit $LASTEXITCODE
}

if (-not (Test-Path -LiteralPath $OutputFile)) {
    Write-Error "Export finished but output file was not created: $OutputFile"
    exit 1
}

$SizeMB = [Math]::Round((Get-Item -LiteralPath $OutputFile).Length / 1MB, 2)
Write-Host "SUCCESS: Built $OutputFile ($SizeMB MB)"
