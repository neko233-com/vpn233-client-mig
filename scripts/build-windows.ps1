#Requires -Version 7.3
using namespace System.IO
using namespace System.IO.Compression

# Portable desktop preview only. Never ship the compiler's output directory.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$env:CWANG = '0'
$root = Split-Path -Parent $PSScriptRoot
$stage = Join-Path $root 'build/desktop'
$out = Join-Path $root 'build/windows-x64'
$name = 'VPN233-windows-x64.zip'
$files = @('vpn233.exe', 'NotoSansSC-OFL.txt')

function Assert-PlainPath([string]$path, [bool]$directory = $false) {
    try { $item = Get-Item -LiteralPath $path -Force }
    catch [System.Management.Automation.ItemNotFoundException] { return }
    if ($item.PSIsContainer -ne $directory -or $item.LinkType -or
        ($item.Attributes -band [FileAttributes]::ReparsePoint)) {
        throw "Unexpected Windows package path: $path"
    }
}

function Assert-WindowsApp([string]$path) {
    $manifest = Get-Content -LiteralPath "$stage/wang.pack.json" -Raw | ConvertFrom-Json
    $image = $manifest.retention.image
    $pe = [File]::ReadAllBytes($path)
    if ($manifest.format -cne 'wang-pack/1' -or $manifest.package -cne 'vpn233' -or
        $manifest.target -cne 'bin-aot' -or $manifest.mode -cne 'app' -or
        $manifest.package_version -cnotmatch '^\d+\.\d+\.\d+(?:[-+].*)?$' -or
        $image.file -cne 'vpn233.exe' -or $image.format -cne 'Pe' -or
        $image.bytes -ne $pe.Length -or $image.appended_bytes -ne 0 -or
        'user32.dll' -notin $image.imports.libraries -or 'gdi32.dll' -notin $image.imports.libraries) {
        throw 'Unexpected Wang Windows app manifest'
    }
    if ($pe.Length -lt 64 -or [BitConverter]::ToUInt16($pe,0) -ne 0x5a4d) { throw 'Invalid DOS header' }
    # e_lfanew, PE signature, AMD64 machine, PE32+ optional header, GUI subsystem.
    $nt = [BitConverter]::ToUInt32($pe,0x3c)
    if ($nt -lt 64 -or $nt -gt $pe.Length-94 -or [BitConverter]::ToUInt32($pe,$nt) -ne 0x4550 -or
        [BitConverter]::ToUInt16($pe,$nt+4) -ne 0x8664 -or [BitConverter]::ToUInt16($pe,$nt+20) -lt 70 -or
        [BitConverter]::ToUInt16($pe,$nt+24) -ne 0x20b -or [BitConverter]::ToUInt16($pe,$nt+92) -ne 2) {
        throw 'Expected Windows x64 GUI application'
    }
}

function Write-DesktopZip {
    $archive = Join-Path $out $name
    $temporary = Join-Path $out ([Guid]::NewGuid().ToString('N') + '.tmp')
    $zip = [ZipFile]::Open($temporary, [ZipArchiveMode]::Create)
    try {
        try {
            foreach ($file in $files) {
                $entry = [ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $stage $file), "VPN233/$file")
                $entry.ExternalAttributes = 0x20
            }
        } finally { $zip.Dispose() }
        $check = [ZipFile]::OpenRead($temporary)
        try {
            if ($check.Entries.Count -ne $files.Count) { throw 'Unexpected ZIP entry count' }
            foreach ($file in $files) {
                $entry = $check.GetEntry("VPN233/$file")
                if (!$entry -or $entry.ExternalAttributes -ne 0x20) { throw "Invalid Windows ZIP entry: $file" }
                $stream = $entry.Open()
                try {
                    if ((Get-FileHash -InputStream $stream).Hash -ne (Get-FileHash -LiteralPath (Join-Path $stage $file)).Hash) {
                        throw "Windows ZIP data mismatch: $file"
                    }
                } finally { $stream.Dispose() }
            }
        } finally { $check.Dispose() }
        $digest = (Get-FileHash -LiteralPath $temporary -Algorithm SHA256).Hash.ToLowerInvariant()
        [File]::Move($temporary, $archive, $true)
        $stream = [File]::Open($temporary, [FileMode]::CreateNew, [FileAccess]::Write)
        try { $stream.Write([Text.Encoding]::UTF8.GetBytes("$digest  $name`n")) }
        finally { $stream.Dispose() }
        [File]::Move($temporary, "$archive.sha256", $true)
    } finally {
        if (Test-Path -LiteralPath $temporary -PathType Leaf) { Remove-Item -LiteralPath $temporary }
    }
    Write-Host "Verified Windows x64 GUI preview: $archive"
}

Push-Location -LiteralPath $root
try {
    foreach ($dir in (Join-Path $root 'build'), $stage, $out) {
        Assert-PlainPath $dir $true
        [void][Directory]::CreateDirectory($dir)
    }
    foreach ($file in $files + @('vpn233.obj','vpn233.whm','wang.pack.json')) {
        Assert-PlainPath (Join-Path $stage $file)
    }
    Assert-PlainPath (Join-Path $out $name)
    Assert-PlainPath (Join-Path $out "$name.sha256")
    & "$root/scripts/restore-frameworks.ps1"
    wang build-bin src/Window.wang --target windows --mode app -o build/desktop
    Assert-WindowsApp "$stage/vpn233.exe"
    [File]::Copy("$root/resources/NotoSansSC-OFL.txt", "$stage/NotoSansSC-OFL.txt", $true)
    Write-DesktopZip
} finally { Pop-Location }
