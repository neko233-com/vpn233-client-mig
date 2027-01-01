#Requires -Version 7.3
# This application only consumes releases; tags and packaging belong to each UI repository.
param([string]$ArchiveDirectory, [switch]$Offline)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$lock = Get-Content -LiteralPath (Join-Path $root 'frameworks.lock.json') -Raw | ConvertFrom-Json
if ($lock.format -ne 1 -or !$lock.packages.Count) { throw 'Invalid framework lock' }
$packages = Join-Path $root '.packages'
$cache = Join-Path $packages 'archives'
if (!$ArchiveDirectory) { $ArchiveDirectory = $cache }
foreach ($path in @($packages, $cache, $ArchiveDirectory)) {
    [void][IO.Directory]::CreateDirectory($path)
    if ((Get-Item -LiteralPath $path -Force).LinkType) { throw 'Unexpected dependency directory link' }
}
$expected = @{}
foreach ($pkg in $lock.packages) {
    if ($pkg.name -cnotmatch '^WangGUI-[A-Za-z0-9-]+$' -or $pkg.tag -cnotmatch '^v\d+\.\d+\.\d+$' -or
        $pkg.sha256 -cnotmatch '^[a-f0-9]{64}$' -or $pkg.commit -cnotmatch '^[a-f0-9]{40}$' -or $expected.ContainsKey($pkg.name)) {
        throw 'Invalid pinned source identity'
    }
    $expected[$pkg.name] = $pkg
}
$staging = Join-Path $packages ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($staging)
try {
    foreach ($pkg in $lock.packages) {
        $name = $pkg.name
        $tag = $pkg.tag
        $asset = "$name-$tag.zip"
        $archive = Join-Path $ArchiveDirectory $asset
        if (!(Test-Path -LiteralPath $archive -PathType Leaf)) {
            if ($Offline) { throw "Missing offline archive: $asset" }
            $url = "https://github.com/neko233-com/$name/releases/download/$tag/$asset"
            $scratch = Join-Path $staging $asset
            Invoke-WebRequest -Uri $url -OutFile $scratch -MaximumRetryCount 2 -RetryIntervalSec 1
            if ((Get-FileHash -LiteralPath $scratch).Hash -ne $pkg.sha256) { throw "Digest mismatch for $asset" }
            [IO.File]::Copy($scratch, $archive, $false)
        }
        $info = Get-Item -LiteralPath $archive
        if ($info.LinkType -or $info.Length -gt 4MB) { throw "Invalid archive: $asset" }
        $bytes = [IO.File]::ReadAllBytes($archive)
        if ([Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)) -ne $pkg.sha256) { throw "Digest mismatch for $asset" }
        $local = Join-Path $cache $asset
        if (!(Test-Path -LiteralPath $local)) {
            $stream = [IO.File]::Open($local,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
            try { $stream.Write($bytes) } finally { $stream.Dispose() }
        }
        $zip = [IO.Compression.ZipArchive]::new([IO.MemoryStream]::new($bytes, $false), [IO.Compression.ZipArchiveMode]::Read)
        try {
            $size = 0
            foreach ($entry in $zip.Entries) {
                $item = $entry.FullName
                if ($item -ceq "$name/" -or $item -ceq "$name/src/") { continue }
                $size += $entry.Length
                if ($item -cnotmatch ('^' + [Regex]::Escape($name) + '/(LICENSE|README\.md|wang\.toml|dependencies\.json|src/[A-Za-z0-9_.-]+\.wang)$') -or $size -gt 8MB) {
                    throw "Unexpected content in $asset"
                }
                $target = Join-Path $staging "ui/$item"
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target)
            }
        } finally { $zip.Dispose() }
        $manifest = Get-Content -LiteralPath "$staging/ui/$name/wang.toml" -Raw
        if ($manifest -cnotmatch ('(?m)^name = "' + [regex]::Escape($name) + '"\r?$') -or
            $manifest -cnotmatch ('(?m)^version = "' + [regex]::Escape($tag.Substring(1)) + '"\r?$')) {
            throw "Mismatched package manifest: $asset"
        }
        $dependencies = (Get-Content -LiteralPath "$staging/ui/$name/dependencies.json" -Raw | ConvertFrom-Json).dependencies
        foreach ($dep in $dependencies) {
            $pin = $expected[$dep.name]
            if (!$pin -or $pin.tag -ne $dep.tag -or $pin.sha256 -ne $dep.sha256 -or $pin.commit -ne $dep.commit) {
                throw "Incompatible dependency of $name : $($dep.name)"
            }
        }
    }
    $destination = Join-Path $packages 'ui'
    if (Test-Path -LiteralPath $destination) {
        # Never silently replace files a developer may have edited.
        function Inventory([string]$dir) {
            if ((Get-Item -LiteralPath $dir -Force).LinkType) { throw 'Unexpected package link' }
            foreach ($file in Get-ChildItem -LiteralPath $dir -Recurse -Force) {
                if ($file.LinkType) { throw 'Unexpected package link' }
                if (!$file.PSIsContainer) {
                    [IO.Path]::GetRelativePath($dir, $file.FullName) + ':' + (Get-FileHash -LiteralPath $file.FullName).Hash
                }
            }
        }
        if (Compare-Object -CaseSensitive @(Inventory "$staging/ui") @(Inventory $destination)) {
            throw 'The installed UI tree differs from its verified release. Move .packages/ui aside and restore again.'
        }
    } else {
        [IO.Directory]::Move("$staging/ui", $destination)
    }
    Write-Host "Verified $($lock.packages.Count) locked WangGUI source releases."
} finally {
    $dir = Get-Item -LiteralPath $staging -Force
    if ($dir.LinkType -or $dir.Parent.FullName -ne $packages -or $dir.Name -notmatch '^[a-f0-9]{32}$') { throw 'Unexpected staging path' }
    Remove-Item -LiteralPath $dir.FullName -Recurse -Force
}
