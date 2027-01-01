#Requires -Version 7.3
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture
if (!(($IsWindows -and $arch -eq 'X64') -or ($IsMacOS -and $arch -eq 'Arm64'))) {
    throw 'The desktop gate requires native Windows x64 or macOS arm64.'
}
$root = Split-Path $PSScriptRoot
$extension = if ($IsWindows) { '.exe' } else { '' }
Push-Location $root
try {
    if ((wang version) -ne 'wang 1.1.0') { throw 'This preview pins Wang 1.1.0' }
    wang task check
    foreach ($package in "WangGUI-Canvas","WangGUI-Charts","WangGUI-Controls","WangGUI-Mono","WangGUI-Retro","WangGUI-Window","WangNet-HTTP","WangNet-TLS") {
        wang check "libraries/$package"
    }
    wang test . --strict --wbc --quiet
    wang test . --strict --native --quiet
    foreach ($entry in 'src/Window.wang','editions/Retro','.') {
        $manifest = wang symbols $entry --json | ConvertFrom-Json
        $styles = @($manifest.modules.file | Where-Object { $_ -match '[/\\]WangGUI-(Mono|Retro)[/\\]' })
        if ($entry -eq '.') {
            if ($manifest.modules.file -match 'WangGUI-') { throw 'UI linked into CLI' }
        } else {
            $expected = if ($entry -eq 'editions/Retro') { 'Retro' } else { 'Mono' }
            if ($styles.Count -ne 1 -or $styles[0] -notlike "*WangGUI-$expected*") {
                throw "Unexpected style dependency for $entry"
            }
        }
    }
    wang build-bin tests/Preview.wang -o build/mono-preview
    wang build-bin editions/RetroPreview -o build/retro-preview
    $mono = & "./build/mono-preview/vpn233$extension"
    $retro = & "./build/retro-preview/vpn233-retro$extension"
    if ($mono -notmatch '^\d+$' -or $retro -notmatch '^\d+$' -or $mono -eq $retro) {
        throw 'Missing desktop frame or palette-only variant'
    }
    Write-Host "Desktop indexed frame CRCs: Mono=$mono, Retro=$retro"
    wang build-bin tests/WindowSmoke.wang -o build/window-smoke
    wang build-bin editions/RetroSmoke -o build/retro-smoke
    & "./build/window-smoke/vpn233$extension"
    & "./build/retro-smoke/vpn233-retro$extension"
    & "$root/scripts/check-loopback.ps1"
    & "$root/scripts/check-https.ps1"
    wang task build
    wang task fetch
    if ($IsWindows) {
        wang task desktop
        wang task retro
    } else {
        wang task macos
    }
} finally { Pop-Location }
