param(
    [ValidateRange(0,600)][int]$ObserveSeconds=0,
    [switch]$CycleHighContrast,
    [ValidateRange(0,90)][int]$ManualSeconds=0
)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
if (-not ('M8Windows' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class M8Windows {
    [StructLayout(LayoutKind.Sequential)] private struct Contrast {
        public uint size, flags;
        public IntPtr scheme;
    }
    [DllImport("user32.dll", EntryPoint="SystemParametersInfoW", SetLastError=true)]
    private static extern bool Parameters(uint action, uint size, ref Contrast data, uint options);
    private static Contrast Read() {
        var data=new Contrast {size=(uint)Marshal.SizeOf(typeof(Contrast))};
        if(!Parameters(0x42,data.size,ref data,0)) throw new System.ComponentModel.Win32Exception();
        return data;
    }
    public static bool HighContrast() { return (Read().flags & 1)!=0; }
    public static void SetContrast(bool enabled) {
        var data=Read();
        if(((data.flags & 1)!=0)==enabled) return;
        data.scheme=IntPtr.Zero;
        data.flags=enabled ? data.flags | 1u : data.flags & ~1u;
        // Notify applications without requesting persistence to the profile.
        if(!Parameters(0x43,data.size,ref data,2)) throw new System.ComponentModel.Win32Exception();
    }
    private delegate bool Callback(IntPtr window, IntPtr data);
    [DllImport("user32.dll")] private static extern bool EnumWindows(Callback callback, IntPtr data);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr window, out uint pid);
    [DllImport("user32.dll")] private static extern bool GetClientRect(IntPtr window, out Rect rect);
    [StructLayout(LayoutKind.Sequential)] private struct Rect {public int left,top,right,bottom;}
    [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr window);
    [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
    [DllImport("user32.dll")] private static extern bool SetWindowPos(IntPtr hwnd,IntPtr after,int x,int y,int w,int h,uint flags);
    public static IntPtr Find(uint owner) {
        IntPtr result=IntPtr.Zero;
        EnumWindows((hwnd,data)=>{
            uint pid; Rect r;
            GetWindowThreadProcessId(hwnd,out pid);
            if(pid==owner && GetClientRect(hwnd,out r) && r.right>300 && r.bottom>200){
                result=hwnd;
                return false;
            }
            return true;
        },IntPtr.Zero);
        return result;
    }
    public static bool Move(IntPtr hwnd,uint owner,int x,int y){
        uint pid; GetWindowThreadProcessId(hwnd,out pid);
        return pid==owner && SetWindowPos(hwnd,IntPtr.Zero,x,y,0,0,0x15);
    }
}
'@
}

function Invoke-ContrastCycle([scriptblock]$Inspect) {
    if ([M8Windows]::HighContrast()) {throw 'Refusing to disable an existing high contrast preference'}
    try {
        [M8Windows]::SetContrast($true)
        Start-Sleep -Seconds 3
        if (![M8Windows]::HighContrast()) {throw 'Windows did not enable high contrast'}
        & $Inspect
    } finally {
        [M8Windows]::SetContrast($false)
        Start-Sleep -Seconds 3
        if ([M8Windows]::HighContrast()) {
            [M8Windows]::SetContrast($false)
            if ([M8Windows]::HighContrast()) {throw 'High contrast restoration failed'}
        }
    }
}

if ($ManualSeconds) {
    if (!$CycleHighContrast -or $ObserveSeconds -or $ManualSeconds -lt 4) {
        throw 'Manual observation requires -CycleHighContrast, 4..90 seconds and no -ObserveSeconds'
    }
    Invoke-ContrastCycle {
        Write-Output 'High contrast enabled for manual observation'
        Start-Sleep -Seconds ($ManualSeconds - 3)
    }
    Write-Output 'High contrast restored'
    return
}

function Read-EditorDisplaySample {
    param($Window,$Process,$Directory,[int]$Index)
    $target=Join-Path $Directory "$Index.json"
    New-Item -ItemType File -Path (Join-Path $Directory "$Index.request") | Out-Null
    for ($attempt=0;$attempt -lt 100;$attempt++) {
        if ($Process.HasExited) { throw 'Editor exited before the display sample' }
        if (Test-Path -LiteralPath $target) { break }
        Start-Sleep -Milliseconds 100
    }
    $sample=Get-Content -LiteralPath $target -Raw | ConvertFrom-Json
    $dpi=[M8Windows]::GetDpiForWindow($Window)
    $contrast=[M8Windows]::HighContrast()
    $sample | Add-Member nativeDpi $dpi
    $sample | Add-Member nativeContrast $contrast
    $sample | Add-Member monitor ([System.Windows.Forms.Screen]::FromHandle($Window).DeviceName)
    $sample | Add-Member matches ($sample.pid -eq $Process.Id -and $dpi -gt 0 -and
        $sample.viewDpi -eq $dpi -and $sample.mediaDpi -eq $dpi -and
        $sample.platformContrast -eq $contrast -and $sample.mediaContrast -eq $contrast -and
        $sample.contrastTheme -eq $contrast -and $sample.focusMatches -eq $true -and $sample.errors -eq 0)
    return $sample
}

function Test-EditorPanelSamples($Samples) {
    $keys=@('side-surface','map-workspace','output-surface','status-surface')
    # The rail is absent when no document or project workspace is available.
    if ($Samples.panels.'rail-surface') {$keys+='rail-surface'}
    foreach ($key in $keys) {
        $expected=if ($key -eq 'side-surface') {2} else {1}
        $normal=$null
        foreach ($sample in $Samples) {
            $colors=$sample.panels.$key
            if ($colors.Count -ne $expected) {throw "Missing or duplicate panel: $key"}
            foreach ($color in $colors) {
                if (($color -eq 4278190080) -ne $sample.nativeContrast) {throw "Contrast mismatch: $key"}
            }
            if (!$sample.nativeContrast) {
                if ($null -eq $normal) {$normal=$colors -join ','}
                if ($normal -ne ($colors -join ',')) {throw "Panel restoration failed: $key"}
            }
        }
    }
}

Push-Location (Split-Path $PSScriptRoot -Parent)
$old=$env:M8_DISPLAY_PROBE
$app=$null
$oldContext=[IntPtr]::Zero
try {
    $folder=New-Item -ItemType Directory -Path ".dart_tool/display-$([guid]::NewGuid())"
    $env:M8_DISPLAY_PROBE=$folder.FullName
    Write-Host "Reports in $($folder.FullName)"
    flutter build windows --release --no-pub --target tool/windows_display_probe.dart
    if ($LASTEXITCODE) {throw 'Probe build failed'}
    $oldContext=[M8Windows]::SetThreadDpiAwarenessContext([IntPtr](-4))
    if ($oldContext -eq [IntPtr]::Zero) {throw 'PerMonitorV2 unavailable'}
    $exe=(Resolve-Path build/windows/x64/runner/Release/starcraft_map_editor.exe).Path
    $profileDir=Join-Path $folder.FullName 'profile'
    New-Item -ItemType Directory -Path $profileDir | Out-Null
    $app=Start-Process -FilePath $exe -WindowStyle Hidden -PassThru -Environment @{LOCALAPPDATA=$profileDir}
    for($attempt=0;$attempt -lt 100;$attempt++){
        $window=[M8Windows]::Find($app.Id)
        if ($window -ne [IntPtr]::Zero) {break}
        Start-Sleep -Milliseconds 100
    }
    if ($window -eq [IntPtr]::Zero) {throw 'No editor window'}
    $screens=@([System.Windows.Forms.Screen]::AllScreens | Sort-Object Primary -Descending)
    $samples=@()
    foreach($screen in $screens){
        if (![M8Windows]::Move($window,$app.Id,($screen.Bounds.X+10),($screen.Bounds.Y+10))) {throw 'Move failed'}
        Start-Sleep -Milliseconds 1200
        $sample=Read-EditorDisplaySample $window $app $folder.FullName $samples.Count
        $samples+=$sample
        if($sample.monitor -ne $screen.DeviceName){throw 'Window did not reach target monitor'}
    }
    if ($CycleHighContrast) {
        $samples+=Invoke-ContrastCycle {
            Read-EditorDisplaySample $window $app $folder.FullName $samples.Count
        }
        $samples+=Read-EditorDisplaySample $window $app $folder.FullName $samples.Count
    }
    $until=[DateTime]::UtcNow.AddSeconds($ObserveSeconds)
    while([DateTime]::UtcNow -lt $until){
        Start-Sleep -Milliseconds 1000
        $samples+=Read-EditorDisplaySample $window $app $folder.FullName $samples.Count
    }
    $samples | ConvertTo-Json -AsArray -Depth 4 | Set-Content (Join-Path $folder.FullName 'samples.json')
    $samples | Format-Table monitor,nativeDpi,mediaDpi,nativeContrast,contrastTheme,errors,matches
    if ($samples.matches -contains $false) {throw 'Display mismatch detected'}
    Test-EditorPanelSamples $samples
    $failures=Join-Path $profileDir 'blackvrice/StarCraftMapEditor/failures'
    foreach ($origin in 'framework','dispatcher') {
        $category=if ($origin -eq 'framework') {'format'} else {'filesystem'}
        $raw=Get-Content -LiteralPath (Join-Path $failures "$origin.json") -Raw
        $data=$raw | ConvertFrom-Json
        if ($raw -match 'private|secret|Users|example\.com' -or $data.origin -ne $origin -or
            $data.category -ne $category -or $data.frames.Count -ne 1 -or $data.frames[0] -ne 'domain:7:8') {
            throw "Failure report mismatch: $origin"
        }
    }
    Write-Output 'Verified focus outlines and two redacted Release reports'
    if (@($samples.nativeDpi | Sort-Object -Unique).Count -lt 2) {Write-Warning 'DPI transition unobserved'}
    if (@($samples.nativeContrast | Sort-Object -Unique).Count -lt 2) {Write-Warning 'Contrast transition unobserved'}
} finally {
    if ($oldContext -ne [IntPtr]::Zero) {[void][M8Windows]::SetThreadDpiAwarenessContext($oldContext)}
    if ($app -and !$app.HasExited) {if (!$app.CloseMainWindow()) {Stop-Process -InputObject $app}}
    $env:M8_DISPLAY_PROBE=$old
    try {
        flutter build windows --release --no-pub --target lib/main.dart
        if ($LASTEXITCODE) {throw 'Normal app restore failed'}
    } finally {Pop-Location}
}
