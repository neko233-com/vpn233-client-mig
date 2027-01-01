#Requires -Version 7.3
. "$PSScriptRoot/native-fixtures.ps1"
Invoke-NativeFixtures {
    # No root is installed. The private leaf key exists only in this new
    # temporary directory for the lifetime of the native test fixture.
    & "$root/scripts/new-test-ca.ps1" -Directory (Join-Path $work 'cert')
    wang build-bin tests/TlsPeer.wang -o (Join-Path $work 'peer')
    wang build-bin src/Fetch.wang -o (Join-Path $work 'fetch')
    wang build-bin tests/TlsTransport.wang -o (Join-Path $work 'transport')
    if ($IsMacOS) {
        wang build-bin src/SecureMain.wang -o (Join-Path $work 'client')
        wang build-bin tests/RefreshSmoke.wang -o (Join-Path $work 'refresh')
        wang build-bin tests/TlsSmoke.wang -o (Join-Path $work 'echo')
    }
    foreach ($i in 0..1) {
        $guard = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0)
        $guards.Add($guard)
        $guard.Start()
        if ($guard.LocalEndpoint.Port -lt 10000) { throw 'Expected five-digit ephemeral ports' }
    }
    $port = $guards[0].LocalEndpoint.Port
    $gw = $guards[1].LocalEndpoint.Port
    foreach ($name in 'config','invalid','redirect','truncated') {
        "https://localhost:$port/$name" | Set-Content (Join-Path $work "$name.source")
    }
    "https://localhost:$port/config`nrefresh=6h" | Set-Content (Join-Path $work 'scheduled.source')
    "https://127.0.0.1:$port/config" | Set-Content (Join-Path $work 'mismatch.source')
    $guards[0].Stop()
    $server = Start-Fixture peer @("$port","$gw")
    if ((Read-Ready $server) -ne 'TLS test peer ready') { throw 'Unexpected TLS endpoint' }

    function Expect([string]$name, [string[]]$params, [int]$exitCode, [string]$expect) {
        $p = Start-Fixture $name $params
        if (!$p.WaitForExit(16000)) { throw "Timed out: $name" }
        $output = $p.StandardOutput.ReadToEnd() + $p.StandardError.ReadToEnd()
        if ($p.ExitCode -ne $exitCode -or !$output.Contains($expect) -or $output -match 'https://|localhost|/config') {
            throw "Unexpected result: $name exit=$($p.ExitCode) expected $exitCode and $expect"
        }
    }
    function Reject([string]$source,[string]$ca,[string]$reason) {
        Expect fetch @("$source.source","cert/$ca.der","127.0.0.1","fail.yaml") 2 $reason
        if (Test-Path (Join-Path $work 'fail.yaml')) { throw 'Rejected download created output' }
        Write-Host "Refused $source / $ca"
    }
    Reject config other 'certificate verification failed'
    Reject mismatch ca 'certificate verification failed'
    Reject redirect ca 'invalid HTTPS response'
    Reject truncated ca 'invalid HTTPS response'
    $argsFetch = @('config.source','cert/ca.der','127.0.0.1','download.yaml')
    Expect fetch $argsFetch 0 'HTTPS download complete'
    $yaml = Get-Content (Join-Path $work 'download.yaml') -Raw
    if (!$yaml.Contains("mixed-port: $gw") -or !$yaml.Contains("port: $port") -or !$yaml.Contains('type: https')) {
        throw 'Unexpected decoded subscription'
    }
    Expect fetch $argsFetch 2 'cannot create new profile'
    Wait-Success (Start-Fixture transport @("$port")) 15
    if ($IsMacOS) {
        $params = @('config.source','--subscription','--ca','cert/ca.der')
        Expect client (@('check') + $params) 0 'upload=123 download=456 total=9999 expire=2000000000'
        Expect client @('check','invalid.source','--subscription','--ca','cert/ca.der') 2 'YAML'
        $guards[1].Stop()
        Wait-Success (Start-Fixture refresh @("$gw")) 30
        $params[0] = "scheduled.source"
        $proxy = Start-Fixture client (@('serve') + $params)
        if ((Read-Ready $proxy) -notlike "VPN233 listening on 127.0.0.1:$gw *") { throw 'Unexpected proxy endpoint' }
        Wait-Success (Start-Fixture echo @("$gw")) 15
    }
}
