$ErrorActionPreference='Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $version=(Select-String -Path pubspec.yaml -Pattern '^version: ([0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)$').Matches.Groups[1].Value
    if (!$version) { throw 'Expected a preview version and build number' }
    flutter build windows --release --no-pub --target lib/main.dart
    if ($LASTEXITCODE) { throw 'Release build failed' }
    $source=(Resolve-Path build/windows/x64/runner/Release).Path
    dart run tool/windows_release_inventory.dart $source
    if ($LASTEXITCODE) { throw 'Release inventory failed' }
    $folder=New-Item -ItemType Directory -Path "build/preview-$([guid]::NewGuid())"
    $archive=Join-Path $folder.FullName "StarCraftMapEditor-$version-windows-x64.zip"
    $unpacked=Join-Path $folder.FullName '설치 확인'
    [IO.Compression.ZipFile]::CreateFromDirectory($source,$archive)
    [IO.Compression.ZipFile]::ExtractToDirectory($archive,$unpacked)
    dart run tool/windows_release_inventory.dart $unpacked
    if ($LASTEXITCODE) { throw 'Extracted inventory failed' }
    $manifest=foreach($file in Get-ChildItem -LiteralPath $source -File -Recurse -Force){
        $name=[IO.Path]::GetRelativePath($source,$file.FullName)
        $hash=(Get-FileHash -LiteralPath $file.FullName).Hash
        if ((Get-FileHash -LiteralPath (Join-Path $unpacked $name)).Hash -ne $hash) {
            throw "Extracted file differs: $name"
        }
        "$hash  $name"
    }
    $manifest | Sort-Object | Set-Content -LiteralPath "$archive.files.sha256" -Encoding utf8NoBOM
    "$((Get-FileHash -LiteralPath $archive).Hash)  $([IO.Path]::GetFileName($archive))" |
        Set-Content -LiteralPath "$archive.sha256" -Encoding utf8NoBOM
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'check_windows_preview.ps1') -Destination $folder.FullName
    Write-Output $archive
} finally {
    Pop-Location
}
