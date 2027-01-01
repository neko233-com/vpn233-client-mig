#Requires -Version 7.3
using namespace System.IO
using namespace System.IO.Compression

# Test only the preview files produced by this checkout, never installed apps.
. "$PSScriptRoot/native-fixtures.ps1"
$target = if ($IsWindows) { 'windows-x64' } else { 'macos-arm64' }
$package = "VPN233-$target.zip"
$archive = Join-Path $root "build/$target/$package"
$manifestDir = if ($IsWindows) { 'desktop' } else { 'macos-arm64/obj-vpn233' }
$manifest = Get-Content -LiteralPath "$root/build/$manifestDir/wang.pack.json" -Raw | ConvertFrom-Json
$versions = @(Select-String -LiteralPath "$root/wang.toml" -Pattern '^version\s*=\s*"([^"]+)"\s*$')
if ($versions.Count -ne 1) { throw 'Expected a single Wang package version' }
$version = $versions[0].Matches[0].Groups[1].Value
if ($manifest.package -cne 'vpn233' -or $manifest.package_version -cne $version) { throw 'Unexpected package version' }
$expected = "VPN233 $version"
$checker = Join-Path $root 'scripts/check-archive.ps1'

Invoke-NativeFixtures {
    $install = Join-Path $work 'preview app'
    & $checker -Archive $archive -Target $target -Destination $install
    $collision = $false
    try { & $checker -Archive $archive -Target $target -Destination $install }
    catch { $collision = $true }
    if (!$collision) { throw 'Existing destination was reused' }
    $entry = if ($IsWindows) { 'preview app/VPN233' } else { 'preview app/VPN233.app/Contents/MacOS' }
    if ($IsMacOS) {
        $bundle = Join-Path $install 'VPN233.app'
        /usr/bin/codesign --verify --strict $bundle
        /usr/bin/plutil -lint "$bundle/Contents/Info.plist"
        $actual = /usr/bin/plutil -extract VPN233PackageVersion raw -o - "$bundle/Contents/Info.plist"
        if ($actual -cne $version) { throw 'Wrong package version after extracting application' }
    }

    function Check-Diagnostic([string]$folder, [string[]]$options, [string]$want, [int]$code = 0) {
        $p = Start-Fixture $folder $options
        if (!$p.WaitForExit(15000)) { throw "Diagnostic timed out: $folder" }
        $output = $p.StandardOutput.ReadToEnd().Trim()
        $errors = $p.StandardError.ReadToEnd().Trim()
        if ($p.ExitCode -ne $code -or $output -cne $want -or ($code -eq 0 -and $errors)) {
            throw "Unexpected packaged diagnostic result: $folder, exit $($p.ExitCode)"
        }
    }
    Check-Diagnostic $entry @('--version') $expected
    Check-Diagnostic $entry @('--check-window') "$expected | native window: 2 frames committed"
    Check-Diagnostic $entry @('--check-window','extra') '' 2
    if (@(Get-ChildItem -LiteralPath $work -Force).Count -ne 1) { throw 'Packaged diagnostics changed the working directory' }
    Write-Host "Extracted $target $expected : version, real window frames and clean exit passed"

    # CLI and import tools must agree with the desktop; never put them in its ZIP.
    $tools = @('cli','fetch')
    if ($IsMacOS) { $tools += 'macos-arm64/cli','macos-arm64/fetch' }
    foreach ($tool in $tools) {
        $binary = Join-Path $root "build/$tool/$filename"
        $lines = @(& $binary --version)
        if ($lines.Count -ne 1 -or $lines[0] -cne $expected) { throw "Version mismatch for $tool" }
    }

    $copy = Join-Path $work $package
    function Assert-Rejected([string]$scenario, [string]$path) {
        $rejected = $false
        try { & $checker -Archive $copy -Target $target -Destination $path }
        catch { $rejected = $true }
        if (!$rejected -or (Test-Path -LiteralPath $path)) {
            throw "Invalid package accepted or extracted: $scenario"
        }
    }

    # Recomputed sidecars on invalid fixtures must never be sufficient.
    foreach ($scenario in 'checksum','extra','duplicate','content') {
        [File]::Copy($archive,$copy,$true)
        if ($scenario -ne 'checksum') {
            $zip = [ZipFile]::Open($copy,[ZipArchiveMode]::Update)
            try {
                $notice = $zip.Entries | Where-Object { $_.Name -ceq 'NotoSansSC-OFL.txt' }
                if (!$notice) { throw 'Missing fixture notice' }
                if ($scenario -eq 'extra') {
                    [void]$zip.CreateEntry('unexpected.txt')
                } elseif ($scenario -eq 'duplicate') {
                    [void]$zip.CreateEntry($notice.FullName)
                } else {
                    # Modify the notice only, never the executable.
                    $stream = $notice.Open()
                    try { $stream.WriteByte(0) } finally { $stream.Dispose() }
                }
            } finally { $zip.Dispose() }
        }
        $digest = (Get-FileHash -LiteralPath $copy -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($scenario -eq 'checksum') { $digest = '0' * 64 }
        [File]::WriteAllText("$copy.sha256","$digest  $package`n")
        Assert-Rejected $scenario (Join-Path $work "invalid-$scenario")
    }
    Write-Host "Archive rejects existing destinations, wrong checksum, additional or duplicate entries and changed content"
}
