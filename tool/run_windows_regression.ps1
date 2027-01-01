param([string]$KeyboardAssets,[switch]$UseExistingRunner)
$ErrorActionPreference='Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
$oldHelper=$env:MAP_ARCHIVE_HELPER_PATH
$oldUms=$env:UMS_ACCEPTANCE_DIR
$oldR03=$env:R03_EXPORT_DIR
try {
    $folder=New-Item -ItemType Directory -Path ".dart_tool/maps-$([guid]::NewGuid())"
    Write-Host "Reports in $($folder.FullName)"
    if ($UseExistingRunner) {
        . "$PSScriptRoot/isolated_windows_runner.ps1"
        $runner=New-IsolatedWindowsRunner -Folder $folder.FullName -Target windows_map_regression
    } else {
        flutter build windows --release --no-pub --target tool/windows_map_regression.dart
        if ($LASTEXITCODE) {throw 'QA build failed'}
        $runner=(Resolve-Path build/windows/x64/runner/Release).Path
    }
    $env:MAP_ARCHIVE_HELPER_PATH=Join-Path $runner 'map_archive_helper.exe'
    $env:UMS_ACCEPTANCE_DIR=$folder.FullName
    $env:R03_EXPORT_DIR=$folder.FullName
    flutter test --no-pub -r expanded test/integration/ums_creation_roundtrip_test.dart test/integration/doodad_deletion_roundtrip_test.dart test/integration/document_transfer_roundtrip_test.dart test/integration/mixed_document_transfer_roundtrip_test.dart test/integration/multi_map_workspace_roundtrip_test.dart
    if ($LASTEXITCODE) {throw 'Map fixture tests failed'}
    $profilePath="$($folder.FullName)/profile"
    New-Item -ItemType Directory -Path $profilePath | Out-Null
    $app=Start-Process -FilePath (Join-Path $runner 'starcraft_map_editor.exe') -WindowStyle Hidden -PassThru -Environment @{LOCALAPPDATA=$profilePath; M8_MAPS=$folder.FullName; M8_KEYBOARD_ASSETS=$KeyboardAssets}
    if(!$app.WaitForExit(180000)){
        Stop-Process -InputObject $app
        throw 'Workspace timeout'
    }
    if($app.ExitCode -ne 0){throw "Workspace regression failed. See $($folder.FullName)"}
    Get-Content "$($folder.FullName)/reopen-*/report.json"
}finally{
    $env:MAP_ARCHIVE_HELPER_PATH=$oldHelper
    $env:UMS_ACCEPTANCE_DIR=$oldUms
    $env:R03_EXPORT_DIR=$oldR03
    try{
        if (!$UseExistingRunner) {
            flutter build windows --release --no-pub --target lib/main.dart
            if ($LASTEXITCODE) {throw 'Normal app restore failed'}
        }
    }finally{Pop-Location}
}
