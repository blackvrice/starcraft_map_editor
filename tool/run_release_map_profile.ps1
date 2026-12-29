param([ValidateRange(3,30)][int]$Runs=5)
$ErrorActionPreference='Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
$oldCase=$env:M8_CASE
$oldReport=$env:M8_REPORT
try {
    $folder=New-Item -ItemType Directory -Path ".dart_tool/m8-$([guid]::NewGuid())"
    Write-Host "Reports in $($folder.FullName)"
    flutter build windows --release --no-pub --target tool/release_map_profile.dart
    if ($LASTEXITCODE) { throw 'Profile build failed' }
    $exe=(Resolve-Path build/windows/x64/runner/Release/starcraft_map_editor.exe).Path
    $cases=@('small','large','multi')
    for ($i=0; $i -lt $Runs; $i++) {
        for ($j=0; $j -lt 3; $j++) {
            $env:M8_CASE=$cases[($i+$j)%3]
            $env:M8_REPORT=Join-Path $folder.FullName "$i-$env:M8_CASE.json"
            $app=Start-Process -FilePath $exe -WindowStyle Hidden -PassThru
            if (!$app.WaitForExit(90000)) {
                Stop-Process -InputObject $app
                throw "Timeout in $env:M8_CASE"
            }
            if ($app.ExitCode -ne 0) { throw "Failed run. See $env:M8_REPORT" }
        }
    }
    dart run tool/summarize_release_map_profile.dart $folder.FullName
    if ($LASTEXITCODE) { throw 'Invalid reports' }
} finally {
    $env:M8_CASE=$oldCase
    $env:M8_REPORT=$oldReport
    try {
        flutter build windows --release --no-pub --target lib/main.dart
        if ($LASTEXITCODE) { throw 'Restore the normal app before using Release' }
    } finally {
        Pop-Location
    }
}
