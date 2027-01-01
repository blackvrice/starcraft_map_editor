# Local ZIP smoke only. Supply the SHA-256 from the trusted build record.
# Requires PowerShell 7.4 or newer for child-only environment overrides.
#Requires -Version 7.4
param(
    [Parameter(Mandatory)][string]$Archive,
    [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{64}$')][string]$ExpectedSha256,
    [switch]$ReadOnlyFiles,
    [string]$Manifest,
    [string]$TestRoot = (Join-Path $PSScriptRoot '../.dart_tool')
)
$ErrorActionPreference='Stop'
$source=(Resolve-Path -LiteralPath $Archive).Path
if ((Get-FileHash -LiteralPath $source).Hash -ne $ExpectedSha256) {throw 'Archive hash mismatch'}
$base=Get-Item -LiteralPath $TestRoot
if (!$base.PSIsContainer -or $base.Attributes -band [IO.FileAttributes]::ReparsePoint) {throw 'Use a local test directory'}
$root=New-Item -ItemType Directory -Path (Join-Path $base.FullName "preview-smoke-$([guid]::NewGuid())")
$copy=Join-Path $root.FullName 'preview.zip'
Copy-Item -LiteralPath $source -Destination $copy
if ((Get-FileHash -LiteralPath $copy).Hash -ne $ExpectedSha256) {throw 'Copied archive hash mismatch'}
$install=Join-Path $root.FullName '맵 편집기'
$local=New-Item -ItemType Directory -Path (Join-Path $root.FullName '시험 사용자')
$sentinel=Join-Path $local.FullName '보존 확인.txt'
Set-Content -LiteralPath $sentinel -Value ([guid]::NewGuid())
$before=(Get-FileHash -LiteralPath $sentinel).Hash
[IO.Compression.ZipFile]::ExtractToDirectory($copy,$install)
function Get-PreviewFiles {
    param([string]$Directory)
    foreach ($entry in Get-ChildItem -LiteralPath $Directory -Force -Recurse) {
        if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) {throw 'Unexpected link'}
        if (!$entry.PSIsContainer) {
            "$((Get-FileHash -LiteralPath $entry.FullName).Hash)  $([IO.Path]::GetRelativePath($Directory,$entry.FullName))"
        }
    }
}
$original=@(Get-PreviewFiles $install)
if ($Manifest) {
    $expected=@(Get-Content -LiteralPath $Manifest -Encoding utf8)
    if ($expected.Count -ne $original.Count -or
        (Compare-Object $expected $original -CaseSensitive)) {
        throw 'Extracted file list or hash differs from the release manifest'
    }
}
foreach ($notice in 'data/licenses/THIRD_PARTY_NOTICES.md','data/flutter_assets/NOTICES.Z') {
    $file=Get-Item -LiteralPath (Join-Path $install $notice)
    if ($file.PSIsContainer -or !$file.Length) {throw "Missing notice: $notice"}
}
if ($ReadOnlyFiles) {
    foreach ($file in Get-ChildItem -LiteralPath $install -File -Recurse -Force) {
        $file.IsReadOnly=$true
    }
}
$app=Start-Process -FilePath (Join-Path $install 'starcraft_map_editor.exe') -WorkingDirectory $install -WindowStyle Hidden -PassThru -Environment @{
    LOCALAPPDATA=$local.FullName
    APPDATA=$local.FullName
    PATH="$env:SystemRoot\System32;$env:SystemRoot"
}
try {
    Start-Sleep -Seconds 8
    $app.Refresh()
    if ($app.HasExited -or !$app.Responding) {throw 'Preview startup failed'}
} finally {
    if (!$app.HasExited) {
        if (!$app.CloseMainWindow() -or !$app.WaitForExit(5000)) {
            Stop-Process -InputObject $app
            $app.WaitForExit()
        }
    }
}
$target=Get-Item -LiteralPath $install -Force
if (((Get-Item -LiteralPath $root.FullName).Attributes -band [IO.FileAttributes]::ReparsePoint) -or
    !$target.PSIsContainer -or $target.Parent.FullName -ne $root.FullName -or
    $target.FullName -ne $install -or $target.Attributes -band [IO.FileAttributes]::ReparsePoint) {
    throw 'Refusing cleanup outside the newly extracted test directory'
}
if (Compare-Object $original @(Get-PreviewFiles $install)) {throw 'Installation contents changed'}
if ($ReadOnlyFiles) {
    foreach ($file in Get-ChildItem -LiteralPath $install -File -Recurse -Force) {
        if (!$file.IsReadOnly) {throw "Read-only attribute changed: $($file.Name)"}
    }
    Write-Output 'Verified read-only files including the notice index and Flutter notices'
}
# Only the temporary extraction just created and checked above is disposable.
Remove-Item -LiteralPath $target.FullName -Recurse -Force
if ((Test-Path -LiteralPath $install) -or (Get-FileHash -LiteralPath $sentinel).Hash -ne $before -or
    (Get-FileHash -LiteralPath $source).Hash -ne $ExpectedSha256) {throw 'Removal isolation failed'}
$report=Join-Path $root.FullName 'acceptance.json'
[ordered]@{
    schema=1
    utc=[DateTime]::UtcNow.ToString('o')
    archiveSha256=$ExpectedSha256.ToUpperInvariant()
    windowsVersion=[Environment]::OSVersion.Version.ToString()
    architecture=[Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
    flutterOnHostPath=[bool](Get-Command flutter -CommandType Application -ErrorAction SilentlyContinue)
    dartOnHostPath=[bool](Get-Command dart -CommandType Application -ErrorAction SilentlyContinue)
    manifestCompared=[bool]$Manifest
    readOnlyFiles=[bool]$ReadOnlyFiles
    unchangedFiles=$original.Count
    noticeIndexAndFlutterNoticesPresent=$true
    responsiveAfterSeconds=8
    extractionRemoved=$true
    sentinelPreserved=$true
} | ConvertTo-Json | Set-Content -LiteralPath $report -Encoding utf8NoBOM
Write-Output "Verified launch, $($original.Count) unchanged files, removal and sentinel preservation"
Write-Output "Report: $report"
Write-Output "Test profile retained in $($local.FullName)"
