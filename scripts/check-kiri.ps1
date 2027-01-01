#Requires -Version 7.3
param([switch]$SmokeOnly)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$root = Split-Path $PSScriptRoot
$tools = Join-Path $root 'build/toolchain'
$archive = 'wang-1.1.0-x86_64-unknown-linux-musl.tar.gz'
$hash = '9d6465bb8af37459560ba5262f45f182c521a9d719ee0f45b4269beb6cc83888'
$exe = Join-Path $tools 'wang'
if (!(Test-Path -LiteralPath $exe)) {
    New-Item -ItemType Directory -Force $tools | Out-Null
    $file = Join-Path $tools $archive
    if (!(Test-Path $file)) {
        Invoke-WebRequest "https://github.com/neko233-com/wang-lang/releases/download/v1.1.0/$archive" -OutFile $file
    }
    if ((Get-FileHash $file).Hash -ne $hash) { throw 'Linux Wang archive hash mismatch' }
    tar -xzf $file -C $tools wang
}
if ((Get-FileHash $exe).Hash -ne '63412b8b59ceaf38681620231b38f37ca93f5346ed38fa10aa49f06042dce6fc') {
    throw 'Linux Wang executable hash mismatch'
}
$mounts = foreach ($part in 'src','tests','libraries','editions','examples/WidgetGallery','wang.toml','build/toolchain/wang') {
    '--mount'
    "type=bind,src=$(Join-Path $root $part),dst=/app/$part,readonly"
}
$id = kiri run --rm -d --network none --cap-drop ALL --security-opt no-new-privileges --pids-limit 128 -w /app @mounts alpine:3.20 sleep 600
if ($id -notmatch '^[0-9a-f]{64}$') { throw 'Unable to start Kiri container' }
function Wang { kiri exec $id timeout 120 /app/build/toolchain/wang @args }
try {
    Wang version
    Wang check .
    Wang build-bin . -o /tmp/app
    Wang build-bin tests/Smoke.wang -o /tmp/smoke
    Wang build-bin tests/DnsFixture.wang -o /tmp/dns
    kiri exec -d $id /tmp/dns/vpn233
    foreach ($name in 'direct','socks5','http') {
        kiri exec $id /tmp/app/vpn233 check "tests/$name.yaml"
        $extra = @()
        if ($name -eq "direct") { $extra = @("--dns", "127.0.0.1") }
        kiri exec -d $id /tmp/app/vpn233 serve "tests/$name.yaml" @extra
    }
    kiri exec $id timeout 45 /tmp/smoke/vpn233
    if (!$SmokeOnly) {
        Wang format --check src
        Wang format --check tests
        Wang format --check libraries
        Wang format --check examples/WidgetGallery
        foreach ($lib in "Canvas","Controls","Window","Mono","Retro","Charts") {
            Wang check "libraries/WangGUI-$lib"
        }
        Wang build-bin examples/WidgetGallery/Retro -o /tmp/gallery-retro
        kiri exec $id timeout 10 /tmp/gallery-retro/widget-gallery
        Wang build-bin examples/WidgetGallery -o /tmp/gallery
        kiri exec $id timeout 10 /tmp/gallery/widget-gallery
        Wang build-bin examples/WidgetGallery/src/Window.wang --target windows -o /tmp/gallery-win
        Wang check src/Window.wang
        Wang check editions/Retro
        foreach ($entry in "src/Window.wang","editions/Retro",".") {
            $manifest = Wang symbols $entry --json | ConvertFrom-Json
            $styles = @($manifest.modules.file | Where-Object { $_ -match "/WangGUI-(Mono|Retro)/" })
            if ($entry -eq ".") {
                if ($manifest.modules.file -match "WangGUI-") { throw "UI linked into CLI" }
            } else {
                $expected = if ($entry -eq "editions/Retro") { "Retro" } else { "Mono" }
                if ($styles.Count -ne 1 -or $styles[0] -notmatch "/WangGUI-$expected/") {
                    throw "Unexpected style dependency for $entry"
                }
            }
        }
        Wang build-bin tests/Preview.wang -o /tmp/preview
        Wang build-bin editions/RetroPreview -o /tmp/preview-retro
        $mono = kiri exec $id timeout 12 /tmp/preview/vpn233
        $retro = kiri exec $id timeout 12 /tmp/preview-retro/vpn233-retro
        if ($mono -notmatch "^\d+$" -or $retro -notmatch "^\d+$" -or $mono -eq $retro) {
            throw "Desktop layouts are missing or only differ in palette"
        }
        Write-Host "Desktop indexed frame CRCs: Mono=$mono, Retro=$retro"
        Wang build-bin editions/Retro --target windows -o /tmp/desktop-retro
        Wang build-bin editions/RetroSmoke --target windows -o /tmp/retro-smoke
        Wang build-bin src/Window.wang --target windows -o /tmp/desktop
        Wang build-bin tests/WindowSmoke.wang --target windows -o /tmp/window-smoke
        Wang build-bin tests/WorkerSmoke.wang -o /tmp/worker
        kiri exec $id timeout 10 /tmp/worker/vpn233
        Wang test . --strict --quiet
        Wang test . --strict --wbc --quiet
        Wang test . --strict --native --quiet
    }
} finally {
    kiri rm -f $id | Out-Null
}
