#Requires -Version 7.3
using namespace System.IO
using namespace System.IO.Compression
using namespace System.Security.Cryptography

# Verify this host's preview against its own build, not a downloaded
# sidecar alone. No package is executed by this script.
param(
    [Parameter(Mandatory)][string]$Archive,
    [Parameter(Mandatory)][ValidateSet('windows-x64','macos-arm64')][string]$Target,
    [Parameter(Mandatory)][string]$Destination
)
$ErrorActionPreference = 'Stop'
$arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture
$root = Split-Path $PSScriptRoot
$expected = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
if ($IsWindows -and $arch -eq 'X64' -and $Target -ceq 'windows-x64') {
    foreach ($name in 'vpn233.exe','NotoSansSC-OFL.txt') {
        $expected.Add("VPN233/$name", "$root/build/desktop/$name")
    }
} elseif ($IsMacOS -and $arch -eq 'Arm64' -and $Target -ceq 'macos-arm64') {
    foreach ($name in 'MacOS/vpn233','Info.plist','Resources/AppIcon.icns','Resources/NotoSansSC-OFL.txt','_CodeSignature/CodeResources') {
        $path = "VPN233.app/Contents/$name"
        $expected.Add($path, "$root/build/macos-arm64/$path")
    }
} else { throw 'Archive target must match the native desktop host' }

if (![Path]::IsPathFullyQualified($Destination)) { throw 'Absolute destination required' }
$destination = [Path]::TrimEndingDirectorySeparator([Path]::GetFullPath($Destination))
$parent = [Directory]::GetParent($destination)
if (!$parent -or !$parent.Exists -or $parent.LinkTarget -or ($parent.Attributes -band [FileAttributes]::ReparsePoint) -or
    [Path]::GetFileName($destination).IndexOfAny([Path]::GetInvalidFileNameChars()) -ge 0 -or
    (Test-Path -LiteralPath $destination) -or [DirectoryInfo]::new($destination).LinkTarget) {
    throw 'Expected an unused destination inside an existing build or fixture directory'
}

function Read-Bounded([string]$path, [long]$limit) {
    $info = Get-Item -LiteralPath $path -Force
    if ($info -isnot [FileInfo] -or ($info.Attributes -band [FileAttributes]::ReparsePoint)) {
        throw 'Expected a regular file'
    }
    $stream = $info.OpenRead()
    try {
        if ($stream.Length -lt 1 -or $stream.Length -gt $limit) { throw 'Invalid input size' }
        $data = [byte[]]::new($stream.Length)
        $stream.ReadExactly($data,0,$data.Length)
        if ($stream.ReadByte() -ne -1) { throw 'Input size changed during validation' }
        return ,$data
    } finally { $stream.Dispose() }
}

$name = "VPN233-$Target.zip"
if (![StringComparer]::Ordinal.Equals([Path]::GetFileName($Archive),$name)) { throw 'Unexpected ZIP name' }
$bytes = Read-Bounded $Archive 64MB
$hash = [Convert]::ToHexString([SHA256]::HashData($bytes)).ToLowerInvariant()
$sidecar = Read-Bounded "$Archive.sha256" 256
if (![StringComparer]::Ordinal.Equals([Text.Encoding]::ASCII.GetString($sidecar),"$hash  $name`n")) {
    throw 'Invalid ZIP checksum'
}

# These small, seekable ZIPs have no comments, split disks or ZIP64 data.
# Bound entry tables before asking ZipArchive to materialize them.
$eocd = $bytes.Length-22
if ($eocd -lt 0 -or [BitConverter]::ToUInt32($bytes,$eocd) -ne 0x06054b50 -or
    [BitConverter]::ToUInt32($bytes,$eocd+4) -ne 0 -or
    [BitConverter]::ToUInt16($bytes,$eocd+8) -ne $expected.Count -or
    [BitConverter]::ToUInt16($bytes,$eocd+10) -ne $expected.Count -or
    [BitConverter]::ToUInt16($bytes,$eocd+20) -ne 0) { throw 'Invalid ZIP directory' }
$pos = [BitConverter]::ToUInt32($bytes,$eocd+16)
$size = [BitConverter]::ToUInt32($bytes,$eocd+12)
if ($size -gt 4096 -or $pos+$size -ne $eocd) { throw 'Invalid ZIP directory bounds' }

$verified = @{}
$zip = [ZipArchive]::new([MemoryStream]::new($bytes,$false),[ZipArchiveMode]::Read)
try {
    if ($zip.Entries.Count -ne $expected.Count) { throw 'Unexpected file count' }
    $next = 0L
    $total = 0L
    foreach ($entry in $zip.Entries) {
        $item = $entry.FullName
        if (!$expected.ContainsKey($item) -or $verified.ContainsKey($item)) { throw 'Unexpected or duplicate ZIP entry' }
        $total += $entry.Length
        if ($entry.Length -lt 1 -or $entry.Length -gt 48MB -or $total -gt 64MB) { throw 'Invalid ZIP entry size' }

        # Also reject misleading names or hidden local records. The build
        # writes local headers in central directory order, with ASCII names.
        $offset = [BitConverter]::ToUInt32($bytes,$pos+42)
        if ($offset -ne $next -or [BitConverter]::ToUInt32($bytes,$offset) -ne 0x04034b50 -or
            [BitConverter]::ToUInt32($bytes,$pos) -ne 0x02014b50 -or
            [BitConverter]::ToUInt16($bytes,$offset+26) -ne $item.Length -or
            [BitConverter]::ToUInt16($bytes,$pos+28) -ne $item.Length -or
            [Text.Encoding]::ASCII.GetString($bytes,$offset+30,$item.Length) -cne $item -or
            [Text.Encoding]::ASCII.GetString($bytes,$pos+46,$item.Length) -cne $item) {
            throw 'ZIP header mismatch'
        }
        # The publisher uses a seekable output stream (no data descriptors).
        # Compare flags, compression method, CRC and sizes in both records.
        if (([BitConverter]::ToUInt16($bytes,$offset+6) -band 9) -or
            [BitConverter]::ToUInt32($bytes,$offset+6) -ne [BitConverter]::ToUInt32($bytes,$pos+8) -or
            [BitConverter]::ToUInt32($bytes,$offset+14) -ne [BitConverter]::ToUInt32($bytes,$pos+16) -or
            [BitConverter]::ToUInt32($bytes,$offset+18) -ne $entry.CompressedLength -or
            [BitConverter]::ToUInt32($bytes,$offset+22) -ne $entry.Length) {
            throw 'Inconsistent ZIP entry metadata'
        }
        if ($IsMacOS) {
            $mode = if ($item -ceq 'VPN233.app/Contents/MacOS/vpn233') { 0x81ed0000 } else { 0x81a40000 }
            if ($bytes[$pos+5] -ne 3 -or $entry.ExternalAttributes -ne $mode) { throw 'Invalid Unix file type or permissions' }
        } elseif ($entry.ExternalAttributes -notin 0,0x20) { throw 'Unexpected Windows file attributes' }

        $next = $offset+30+$item.Length+[BitConverter]::ToUInt16($bytes,$offset+28)+$entry.CompressedLength
        $pos += 46+$item.Length+[BitConverter]::ToUInt16($bytes,$pos+30)+[BitConverter]::ToUInt16($bytes,$pos+32)
        $original = Get-Item -LiteralPath $expected[$item] -Force
        if ($original -isnot [FileInfo] -or $original.LinkTarget -or $original.Length -ne $entry.Length) {
            throw "Unexpected build output: $item"
        }
        $payload = [byte[]]::new($entry.Length)
        $s = $entry.Open()
        try {
            $s.ReadExactly($payload,0,$payload.Length)
            if ($s.ReadByte() -ne -1) { throw 'ZIP payload exceeds declared size' }
        } finally { $s.Dispose() }
        if ([Convert]::ToHexString([SHA256]::HashData($payload)) -cne (Get-FileHash -LiteralPath $original.FullName -Algorithm SHA256).Hash) {
            throw "ZIP payload differs from build output: $item"
        }
        $verified[$item] = $payload
    }
    if ($pos -ne $eocd -or $next -ne $eocd-$size) { throw 'Unexpected ZIP layout' }
} finally { $zip.Dispose() }

# No files are created until every member matches the current build. Use
# known names only, and publish with a no-replace directory move.
$stage = [Path]::Combine($parent.FullName, ('vpn233-unpack-'+[guid]::NewGuid().ToString('N')))
if ((Test-Path -LiteralPath $stage) -or [DirectoryInfo]::new($stage).LinkTarget) { throw 'Unexpected staging directory' }
[void][Directory]::CreateDirectory($stage)
try {
    foreach ($item in $expected.Keys) {
        $file = [Path]::Combine($stage,$item)
        [void][Directory]::CreateDirectory([Path]::GetDirectoryName($file))
        $stream = [File]::Open($file,[FileMode]::CreateNew,[FileAccess]::Write,[FileShare]::None)
        try { $stream.Write($verified[$item],0,$verified[$item].Length) } finally { $stream.Dispose() }
        if ($IsMacOS) {
            $permissions = if ($item -ceq 'VPN233.app/Contents/MacOS/vpn233') { 493 } else { 420 }
            [File]::SetUnixFileMode($file,[UnixFileMode]$permissions)
            if ([File]::GetUnixFileMode($file) -ne $permissions) { throw 'Cannot restore Unix file permissions' }
        }
    }
    [Directory]::Move($stage,$destination)
} finally {
    if ([Directory]::Exists($stage)) {
        $dir = Get-Item -LiteralPath $stage -Force
        if ($dir.LinkType -or $dir.Parent.FullName -cne $parent.FullName -or $dir.Name -cnotmatch '^vpn233-unpack-[0-9a-f]{32}$') {
            throw 'Unexpected temporary directory'
        }
        Remove-Item -LiteralPath $dir.FullName -Recurse -Force
    }
}
Write-Host "Verified and extracted $name against the native build."
