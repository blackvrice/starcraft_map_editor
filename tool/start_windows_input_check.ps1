param([string]$Assets, [switch]$ImeProbe)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$configuration = if ($ImeProbe) {'Debug'} else {'Release'}
$runner = Join-Path $root "build/windows/x64/runner/$configuration"
$exe = Join-Path $runner 'starcraft_map_editor.exe'
if (!$ImeProbe -and !(Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'Build Windows Release first' }
if (!$Assets) {
    $settings = Join-Path $env:LOCALAPPDATA 'blackvrice/StarCraftMapEditor/settings.json'
    if (Test-Path -LiteralPath $settings) {
        $Assets = (Get-Content -LiteralPath $settings -Raw | ConvertFrom-Json).starcraftInstallationPath
    }
}
if (!$Assets -or !(Test-Path -LiteralPath $Assets -PathType Container)) {
    throw 'Specify the local StarCraft installation with -Assets'
}
$folder = New-Item -ItemType Directory -Path (Join-Path $root ".dart_tool/input-$([guid]::NewGuid())")
$profileDir = Join-Path $folder.FullName 'profile'
$appDir = New-Item -ItemType Directory -Path (Join-Path $profileDir 'blackvrice/StarCraftMapEditor') -Force
@{starcraftInstallationPath=$Assets} | ConvertTo-Json |
    Set-Content -LiteralPath (Join-Path $appDir.FullName 'settings.json') -Encoding utf8NoBOM
$environment = @{LOCALAPPDATA=$profileDir}
if ($ImeProbe) {
    $environment.M8_INPUT_DIR = $folder.FullName
    $copy = Join-Path $folder.FullName 'runner'
    Push-Location $root
    try {
        flutter build windows --debug --no-pub --target tool/windows_ime_probe.dart
        if ($LASTEXITCODE) { throw 'IME probe build failed' }
        Copy-Item -LiteralPath $runner -Destination $copy -Recurse
    } finally {
        try {
            flutter build windows --debug --no-pub --target lib/main.dart
            if ($LASTEXITCODE) { throw 'Debug app restoration failed' }
        } finally { Pop-Location }
    }
    $exe = Join-Path $copy 'starcraft_map_editor.exe'
}
$app = Start-Process -FilePath $exe -WorkingDirectory $folder.FullName -WindowStyle Normal -PassThru -Environment $environment
[pscustomobject]@{ProcessId=$app.Id; Folder=$folder.FullName}
