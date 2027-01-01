param([ValidateRange(3,30)][int]$Runs=5,[string]$AssetPath,[switch]$CompareDensity,[switch]$UseExistingRunner)
$ErrorActionPreference='Stop'
if ($CompareDensity -and !$AssetPath) {throw 'Density comparison requires -AssetPath'}
Push-Location (Split-Path $PSScriptRoot -Parent)
$oldCase=$env:M8_CASE
$oldReport=$env:M8_REPORT
$oldAssets=$env:M8_ASSETS
try {
    $folder=New-Item -ItemType Directory -Path ".dart_tool/m8-$([guid]::NewGuid())"
    Write-Host "Reports in $($folder.FullName)"
    $runner='build/windows/x64/runner/Release'
    if ($UseExistingRunner) {
        . "$PSScriptRoot/isolated_windows_runner.ps1"
        $runner=New-IsolatedWindowsRunner -Folder $folder.FullName -Target release_map_profile
    } else {
        flutter build windows --release --no-pub --target tool/release_map_profile.dart
        if ($LASTEXITCODE) { throw 'Profile build failed' }
    }
    $exe=(Resolve-Path "$runner/starcraft_map_editor.exe").Path
    $cases=@('small','large','multi')
    if ($AssetPath) {
        $env:M8_ASSETS=(Resolve-Path -LiteralPath $AssetPath).Path
        $cases=@('dense')
        if ($CompareDensity) {
            $cases=@('dense','clustered','varied')
            foreach ($case in $cases) {New-Item -ItemType Directory -Path "$folder/$case" | Out-Null}
        }
    }
    for ($i=0; $i -lt $Runs; $i++) {
        for ($j=0; $j -lt $cases.Count; $j++) {
            $env:M8_CASE=$cases[($i+$j)%$cases.Count]
            $target=if ($CompareDensity) {Join-Path $folder.FullName $env:M8_CASE} else {$folder.FullName}
            $env:M8_REPORT=Join-Path $target "$i-$env:M8_CASE.json"
            Write-Host "Run $($i+1) $env:M8_CASE"
            $app=Start-Process -FilePath $exe -WindowStyle Hidden -PassThru
            if (!$app.WaitForExit(150000)) {
                Stop-Process -InputObject $app
                throw "Timeout in $env:M8_CASE"
            }
            if ($app.ExitCode -ne 0) { throw "Failed run. See $env:M8_REPORT" }
        }
    }
    if ($CompareDensity) {
        dart run tool/summarize_release_map_profile.dart --compare $folder.FullName
    } else {
        dart run tool/summarize_release_map_profile.dart $folder.FullName
    }
    if ($LASTEXITCODE) { throw 'Invalid reports' }
} finally {
    $env:M8_CASE=$oldCase
    $env:M8_REPORT=$oldReport
    $env:M8_ASSETS=$oldAssets
    try {
        if (!$UseExistingRunner) {
            flutter build windows --release --no-pub --target lib/main.dart
            if ($LASTEXITCODE) { throw 'Restore the normal app before using Release' }
        }
    } finally {
        Pop-Location
    }
}
