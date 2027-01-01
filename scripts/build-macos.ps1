#Requires -Version 7.3
using namespace System.IO
using namespace System.IO.Compression

# Preview bundles only. Cross-builds are not a Gatekeeper or native launch test.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'build/macos-arm64'

function New-BuildDirectory([string]$path) {
    if (!(Test-Path -LiteralPath $path)) { [void][Directory]::CreateDirectory($path) }
    $item = Get-Item -LiteralPath $path -Force
    if (!$item.PSIsContainer -or $item.LinkType) { throw "Unexpected build directory: $path" }
}

function Assert-Arm64App([string]$path) {
    $m = [File]::ReadAllBytes($path)
    # Little-endian 64-bit Mach-O, CPU_TYPE_ARM64, MH_EXECUTE.
    if ($m.Length -lt 32 -or [BitConverter]::ToInt32($m,0) -ne 0xfeedfacf -or
        [BitConverter]::ToInt32($m,4) -ne 0x0100000c -or [BitConverter]::ToInt32($m,12) -ne 2) {
        throw "Not an arm64 Mach-O executable: $path"
    }
    $end = 32L + [BitConverter]::ToUInt32($m,20)
    $pos = 32L
    $min = 0
    for ($i = 0; $i -lt [BitConverter]::ToUInt32($m,16); $i++) {
        if ($end -gt $m.Length -or $pos + 8 -gt $end) { throw 'Invalid Mach-O command table' }
        $size = [BitConverter]::ToUInt32($m,$pos + 4)
        if ($size -lt 8 -or $pos + $size -gt $end) { throw 'Invalid Mach-O load command' }
        if ([BitConverter]::ToUInt32($m,$pos) -eq 0x32) {
            # LC_BUILD_VERSION; derive LSMinimumSystemVersion from the compiler output.
            if ($size -lt 24 -or [BitConverter]::ToUInt32($m,$pos+8) -ne 1) { throw 'Expected PLATFORM_MACOS' }
            $min = [BitConverter]::ToUInt32($m,$pos + 12)
        }
        $pos += $size
    }
    if ($pos -ne $end -or !$min) { throw 'Missing macOS deployment version' }
    return '{0}.{1}.{2}' -f ($min -shr 16),(($min -shr 8) -band 255),($min -band 255)
}

function Write-Icon([string]$path) {
    # ic10 carries a single unmodified 1024x1024 PNG.
    $png = [File]::ReadAllBytes((Join-Path $root 'resources/icon.png'))
    if ([Convert]::ToHexString($png,0,24) -ne '89504E470D0A1A0A0000000D494844520000040000000400') {
        throw 'Expected a 1024x1024 application icon'
    }
    $size = [BitConverter]::GetBytes([Net.IPAddress]::HostToNetworkOrder([int]($png.Length+16)))
    $chunk = [BitConverter]::GetBytes([Net.IPAddress]::HostToNetworkOrder([int]($png.Length+8)))
    [File]::WriteAllBytes($path, [Text.Encoding]::ASCII.GetBytes('icns') + $size +
        [Text.Encoding]::ASCII.GetBytes('ic10') + $chunk + $png)
}

function Write-BundleZip([string]$app, [string[]]$files) {
    $buffer = [MemoryStream]::new()
    $zip = [ZipArchive]::new($buffer, [ZipArchiveMode]::Create, $true)
    try {
        foreach ($file in $files) {
            $name = "$app.app/Contents/$file"
            $entry = [ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $out $name), $name)
            # Unix regular files: 0755 for the executable, 0644 for resources.
            $entry.ExternalAttributes = if ($file.StartsWith('MacOS/')) { 0x81ed0000 } else { 0x81a40000 }
        }
    } finally { $zip.Dispose() }
    $bytes = $buffer.ToArray()
    $buffer.Dispose()

    # .NET writes the host OS into "version made by". On Windows, the Unix
    # permission bits would be ignored at extraction unless we set the OS too.
    $eocd = $bytes.Length - 22
    if ([BitConverter]::ToUInt32($bytes,$eocd) -ne 0x06054b50 -or
        [BitConverter]::ToUInt16($bytes,$eocd+10) -ne $files.Count) { throw 'Unexpected ZIP layout' }
    $pos = [BitConverter]::ToUInt32($bytes,$eocd+16)
    foreach ($file in $files) {
        if ([BitConverter]::ToUInt32($bytes,$pos) -ne 0x02014b50) { throw 'Invalid ZIP directory' }
        $bytes[$pos+5] = 3
        $pos += 46 + [BitConverter]::ToUInt16($bytes,$pos+28) +
            [BitConverter]::ToUInt16($bytes,$pos+30) + [BitConverter]::ToUInt16($bytes,$pos+32)
    }
    if ($pos -ne $eocd) { throw 'Invalid ZIP directory length' }
    $archive = Join-Path $out "$app-macos-arm64.zip"
    if ((Test-Path -LiteralPath $archive) -and (Get-Item -LiteralPath $archive -Force).LinkType) { throw 'Unexpected archive link' }
    [File]::WriteAllBytes($archive, $bytes)
    $check = [ZipFile]::OpenRead($archive)
    try {
        foreach ($file in $files) {
            $name = "$app.app/Contents/$file"
            $entry = $check.GetEntry($name)
            $mode = if ($file.StartsWith('MacOS/')) { 0x81ed0000 } else { 0x81a40000 }
            if (!$entry -or $entry.ExternalAttributes -ne $mode) { throw "Invalid ZIP entry: $name" }
            $stream = $entry.Open()
            try {
                if ((Get-FileHash -InputStream $stream).Hash -ne (Get-FileHash -LiteralPath (Join-Path $out $name)).Hash) {
                    throw "ZIP data mismatch: $name"
                }
            } finally { $stream.Dispose() }
        }
    } finally { $check.Dispose() }
    Write-Host "Verified macOS arm64 preview: $archive"
}

function Build-Edition([string]$app, [string]$source, [string]$identifier) {
    $binary = $app.ToLowerInvariant()
    $stage = Join-Path $out "obj-$binary"
    $bundle = Join-Path $out "$app.app"
    $contents = Join-Path $bundle 'Contents'
    foreach ($path in $stage, $bundle, $contents, "$contents/MacOS", "$contents/Resources") {
        New-BuildDirectory $path
    }
    $files = @("MacOS/$binary", 'Info.plist', 'Resources/AppIcon.icns', 'Resources/NotoSansSC-OFL.txt')
    if ($IsMacOS) { $files += '_CodeSignature/CodeResources' }
    foreach ($item in Get-ChildItem -LiteralPath $bundle -Recurse -Force) {
        if ($item.LinkType) { throw "Unexpected link: $item" }
        $relative = [Path]::GetRelativePath($contents,$item.FullName).Replace('\','/')
        if (!$item.PSIsContainer -and $relative -cnotin $files) { throw "Unexpected file in bundle: $relative" }
    }

    wang build-bin $source --target macos -o $stage
    $manifest = Get-Content -LiteralPath "$stage/wang.pack.json" -Raw | ConvertFrom-Json
    $image = $manifest.retention.image
    if ($image.file -cne $binary -or $image.format -ne 'MachO' -or 'AppKit' -notin $image.imports.libraries) {
        throw "Unexpected Wang application image for $app"
    }
    if ($manifest.package_version -notmatch '^(\d+\.\d+\.\d+)(?:[-+].*)?$') { throw 'Invalid application version' }
    $version = $Matches[1]
    $exe = Join-Path $contents "MacOS/$binary"
    [File]::Copy((Join-Path $stage $binary), $exe, $true)
    $minimum = Assert-Arm64App $exe
    Write-Icon "$contents/Resources/AppIcon.icns"
    [File]::Copy((Join-Path $root 'resources/NotoSansSC-OFL.txt'), "$contents/Resources/NotoSansSC-OFL.txt", $true)
    $plist = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleIdentifier</key><string>$identifier</string>
  <key>CFBundleName</key><string>$app</string>
  <key>CFBundleDisplayName</key><string>$app</string>
  <key>CFBundleExecutable</key><string>$binary</string>
  <key>CFBundleIconFile</key><string>AppIcon.icns</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>$minimum</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
"@
    [File]::WriteAllText("$contents/Info.plist", $plist)
    [xml]$metadata = [File]::ReadAllText("$contents/Info.plist")
    $declared = $metadata.SelectSingleNode("//key[.='CFBundleExecutable']/following-sibling::*[1]").InnerText
    if ($declared -cne $binary -or !(Test-Path -LiteralPath "$contents/MacOS/$declared" -PathType Leaf)) {
        throw 'Invalid CFBundleExecutable'
    }
    if ($IsMacOS) {
        [File]::SetUnixFileMode($exe, [UnixFileMode]493)
        /usr/bin/plutil -lint "$contents/Info.plist"
        /usr/bin/codesign --force --sign - --timestamp=none $bundle
        /usr/bin/codesign --verify --strict $bundle
    }
    Write-BundleZip $app $files
}

Push-Location -LiteralPath $root
try {
    & "$root/scripts/restore-frameworks.ps1"
    New-BuildDirectory (Join-Path $root 'build')
    New-BuildDirectory $out
    wang build-bin src/SecureMain.wang --target macos -o (Join-Path $out 'cli')
    wang build-bin src/Fetch.wang --target macos -o (Join-Path $out 'fetch')
    [void](Assert-Arm64App (Join-Path $out 'cli/vpn233'))
    [void](Assert-Arm64App (Join-Path $out 'fetch/vpn233'))
    Build-Edition 'VPN233' 'src/Window.wang' 'com.neko233.vpn233.preview'
} finally { Pop-Location }
