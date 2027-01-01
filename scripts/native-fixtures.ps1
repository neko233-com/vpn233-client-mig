#Requires -Version 7.3
# Native test harness: only owns processes it creates.
# No network namespace, installation, external DNS or proxy settings required.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture
if (!(($IsWindows -and $arch -eq 'X64') -or ($IsMacOS -and $arch -eq 'Arm64'))) {
    throw 'Native loopback checks require Windows x64 or macOS arm64'
}
$root = Split-Path $PSScriptRoot
$filename = if ($IsWindows) { 'vpn233.exe' } else { 'vpn233' }
function Invoke-NativeFixtures([scriptblock]$test) {
    $children = [Collections.Generic.List[Diagnostics.Process]]::new()
    $guards = [Collections.Generic.List[Net.Sockets.TcpListener]]::new()

    function Start-Fixture([string]$name, [string[]]$arguments = @()) {
        $info = [Diagnostics.ProcessStartInfo]::new((Join-Path $work $name $filename))
        $info.WorkingDirectory = $work
        $info.UseShellExecute = $false
        $info.CreateNoWindow = $true
        $info.RedirectStandardOutput = $true
        $info.RedirectStandardError = $true
        foreach ($argument in $arguments) { $info.ArgumentList.Add($argument) }
        $process = [Diagnostics.Process]::Start($info)
        $children.Add($process)
        return $process
    }

    function Read-Ready([Diagnostics.Process]$process) {
        $line = $process.StandardOutput.ReadLineAsync()
        if (!$line.Wait(5000)) { throw "No readiness notice from PID $($process.Id)" }
        if (!$line.Result -or $process.HasExited) { throw "PID $($process.Id) exited before readiness" }
        return $line.Result
    }

    function Wait-Success([Diagnostics.Process]$process, [int]$seconds) {
        $fixture = Split-Path -Leaf (Split-Path -Parent $process.StartInfo.FileName)
        if (!$process.WaitForExit($seconds * 1000)) { throw "$fixture PID $($process.Id) timed out" }
        $output = $process.StandardOutput.ReadToEnd()
        if ($process.ExitCode -ne 0) {
            throw "$fixture PID $($process.Id) failed: $output $($process.StandardError.ReadToEnd())"
        }
        if ($output) { Write-Host $output.TrimEnd() }
    }

    $temp = [IO.Directory]::CreateTempSubdirectory('vpn233-loopback-')
    $work = $temp.FullName
    Push-Location $root
    try {
        & $test
    } finally {
        Pop-Location
        foreach ($guard in $guards) { $guard.Stop() }
        $failures = @()
        foreach ($child in $children) {
            try {
                if (!$child.HasExited) {
                    $child.Kill()
                    if (!$child.WaitForExit(5000)) { throw "Timed out stopping PID $($child.Id)" }
                }
            } catch {
                # A child can exit between HasExited and Kill.
                if (!$child.HasExited) { $failures += $_ }
            } finally {
                $child.Dispose()
            }
        }
        if ($failures.Count) { throw $failures[0] }
        $dir = Get-Item -LiteralPath $work
        if ($dir.Name -notlike 'vpn233-loopback-*' -or $dir.LinkType -or
            $dir.Parent.FullName -ne [IO.DirectoryInfo]::new([IO.Path]::GetTempPath()).FullName.TrimEnd([IO.Path]::DirectorySeparatorChar)) {
            throw 'Unexpected loopback directory'
        }
        Remove-Item -LiteralPath $dir.FullName -Recurse -Force
    }
}
