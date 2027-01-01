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
    wang check src/transport/Http1.wang
    wang check src/transport/Tls.wang
    wang test src --strict --wbc --quiet
    wang test src --strict --native --quiet
    foreach ($entry in 'src/Window.wang','examples/WidgetGallery','examples/WidgetGallery/Retro','.') {
        $manifest = wang symbols $entry --json | ConvertFrom-Json
        $styles = @($manifest.modules.file | Where-Object { $_ -match '[/\\]WangGUI-(Mono|Retro)[/\\]' })
        if ($entry -eq '.') {
            if ($manifest.modules.file -match 'WangGUI-') { throw 'UI linked into CLI' }
        } else {
            $expected = if ($entry -eq 'examples/WidgetGallery/Retro') { 'Retro' } else { 'Mono' }
            if ($styles.Count -ne 1 -or $styles[0] -notlike "*WangGUI-$expected*") {
                throw "Unexpected style dependency for $entry"
            }
        }
    }
    wang build-bin tests/Preview.wang -o build/mono-preview
    $preview = "./build/mono-preview/vpn233$extension"
    $empty = & $preview
    $frame = "build/mono-preview/home-$([Guid]::NewGuid()).png"
    try {
        $loaded = & $preview $frame 1 --fixture
        if ($empty -notmatch '^\d+$' -or $loaded -notmatch '^\d+$' -or $empty -eq $loaded) {
            throw 'Missing desktop frame or identical empty and populated dashboards'
        }
        Write-Host "Desktop indexed frame CRCs: empty=$empty, loaded=$loaded"
    } finally {
        if (Test-Path -LiteralPath $frame -PathType Leaf) { Remove-Item -LiteralPath $frame }
    }
    wang build-bin tests/WindowSmoke.wang -o build/window-smoke
    & "./build/window-smoke/vpn233$extension"
    & "$root/scripts/check-loopback.ps1"
    & "$root/scripts/check-workspace.ps1"
    & "$root/scripts/check-https.ps1"
    wang task build
    wang task fetch
    if ($IsWindows) {
        wang task desktop
        $notice = 'build/desktop/NotoSansSC-OFL.txt'
    } else {
        wang task macos
        $notice = 'build/macos-arm64/VPN233.app/Contents/Resources/NotoSansSC-OFL.txt'
    }
    if ((Get-FileHash -LiteralPath $notice).Hash -ne (Get-FileHash -LiteralPath 'resources/NotoSansSC-OFL.txt').Hash) {
        throw 'Desktop package missing the matching font license'
    }
    & "$root/scripts/check-packaged-app.ps1"
} finally { Pop-Location }
