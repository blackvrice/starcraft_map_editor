# Reuse the local native runner only with the same SDK, assets and plugins.
function New-IsolatedWindowsRunner {
    param(
        [Parameter(Mandatory)][string]$Folder,
        [Parameter(Mandatory)][ValidateSet('release_map_profile','windows_map_regression')][string]$Target
    )
    $copy=Join-Path $Folder 'runner'
    $bundle=Join-Path $Folder 'bundle'
    if ((Test-Path -LiteralPath $copy) -or (Test-Path -LiteralPath $bundle)) {
        throw 'Use a fresh QA directory'
    }
    Copy-Item -LiteralPath 'build/windows/x64/runner/Release' -Destination $copy -Recurse
    flutter assemble --no-version-check "--output=$bundle" -dTargetPlatform=windows-x64 -dBuildMode=release "-dTargetFile=tool/$Target.dart" -dTrackWidgetCreation=false -dTreeShakeIcons=true -dDartObfuscation=false release_bundle_windows-x64_assets | Out-Host
    if ($LASTEXITCODE) {throw 'Isolated Release build failed'}
    Copy-Item -LiteralPath "$bundle/windows/app.so" -Destination "$copy/data/app.so" -Force
    return $copy
}
