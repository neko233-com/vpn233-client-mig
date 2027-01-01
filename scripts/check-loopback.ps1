#Requires -Version 7.3
. "$PSScriptRoot/native-fixtures.ps1"
Invoke-NativeFixtures {
    foreach ($name in 'Main', 'DnsFixture', 'DnsSmoke', 'Smoke', 'WorkerSmoke', 'SwitchSmoke', 'ForwardSmoke', 'LatencySmoke', 'UdpSmoke', 'RuleSmoke', 'PoolSmoke', 'StallSmoke') {
        $dir = if ($name -eq 'Main') { 'src' } else { 'tests' }
        wang build-bin "$dir/$name.wang" -o (Join-Path $work $name)
    }

    # Exercise the packaged command, not just in-memory matching functions.
    Copy-Item -LiteralPath (Join-Path $root 'examples/transport.yaml') -Destination $work
    function Assert-Query([string[]]$options, [string]$expected, [int]$code = 0) {
        $cli = Start-Fixture Main $options
        if (!$cli.WaitForExit(5000)) { throw 'Route query timed out' }
        $output = $cli.StandardOutput.ReadToEnd().Trim()
        $err = $cli.StandardError.ReadToEnd().Trim()
        if ($cli.ExitCode -ne $code) { throw "Unexpected exit code: $($cli.ExitCode)" }
        if ($code -eq 0) {
            if ($output -cne $expected -or $err) { throw "Route mismatch: $output $err" }
        } elseif ($output -or !$err.Contains($expected)) { throw "Unexpected query failure: $output $err" }
    }
    Assert-Query @('explain','example.org','transport.yaml','--network','tcp','--port','443','--in-type','http') 'PROXY Relay : AND,((IN-TYPE,HTTP),(DST-PORT,80/443/8080-8088)),Browsing'
    Assert-Query @('explain','example.org','transport.yaml','--network','udp','--port','443') 'REJECT : AND,((NETWORK,UDP),(DST-PORT,443)),REJECT'
    Assert-Query @('route','example.org','transport.yaml','--network','udp','--port','53','--in-type','socks','--src-port','51823') 'PROXY'
    Assert-Query @('route','example.org','transport.yaml') 'incomplete route context' 2
    Write-Host 'Route CLI: original policy, TCP/UDP split and incomplete context passed'
    Assert-Query @('route','ads.blocked.test','transport.yaml','--dns','127.0.0.1:12345,127.0.0.1:12346,127.0.0.1:12347') 'REJECT'
    Assert-Query @('check','transport.yaml','--dns','127.0.0.1,127.0.0.1:53') 'expected an IPv4 DNS resolver list' 2
    Assert-Query @('check','transport.yaml','--dns','127.0.0.1,,127.0.0.2') 'expected an IPv4 DNS resolver list' 2
    Copy-Item -LiteralPath (Join-Path $root 'examples/pool.yaml') -Destination $work
    Assert-Query @('explain','example.org','pool.yaml','--network','udp') 'PROXY Pool [round-robin TCP=2 UDP=1] : DOMAIN-SUFFIX,example.org,Browsing'
    Assert-Query @('route','example.org','pool.yaml','--select','Browsing','REJECT') 'REJECT'
    Assert-Query @('check','pool.yaml','--select','Pool','alpha') 'cannot be selected manually' 2
    Write-Host 'Pool CLI: eligible counts, parent selection and rejected member override passed'

    $names = 'direct','socks5','http'
    $ports = foreach ($name in $names) {
        $guard = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0)
        $guards.Add($guard)
        $guard.Start()
        $guard.LocalEndpoint.Port
    }
    $dnsPeer = Start-Fixture DnsFixture
    $dns = Read-Ready $dnsPeer
    if ($dns -notmatch '^127[.]0[.]0[.]1:[1-9][0-9]{0,4}$') { throw 'Invalid UDP fixture address' }

    $profiles = [Collections.Generic.List[Diagnostics.Process]]::new()
    for ($i = 0; $i -lt $names.Count; $i++) {
        $name = $names[$i]
        $port = $ports[$i]
        $yaml = "mixed-port: $port`n"
        if ($name -eq 'direct') {
            $yaml += "rules:`n  - DOMAIN,blocked.test,REJECT`n  - DOMAIN,localhost,REJECT`n  - MATCH,DIRECT"
        } else {
            $yaml += "proxies:`n  - name: local`n    type: $name`n    server: 127.0.0.1`n    port: $($ports[0])`nrules:`n  - MATCH,PROXY"
        }
        Set-Content -LiteralPath (Join-Path $work "$name.yaml") -Value $yaml -Encoding utf8
        $options = @("$name.yaml")
        if ($name -eq 'direct') { $options += '--dns', $dns }
        Wait-Success (Start-Fixture Main (@('check') + $options)) 5
        # Release each guard only for its new owner. Require the announced
        # endpoint before allowing any other test client to connect.
        $guards[$i].Stop()
        $server = Start-Fixture Main (@('serve') + $options)
        $profiles.Add($server)
        if ((Read-Ready $server) -notlike "VPN233 listening on 127.0.0.1:$port *") {
            throw "Unexpected $name endpoint"
        }
    }
    Wait-Success (Start-Fixture Smoke $ports) 45
    Wait-Success $dnsPeer 5
    Wait-Success (Start-Fixture ForwardSmoke $ports) 30
    foreach ($server in $profiles) {
        if ($server.HasExited) { throw "Listener PID $($server.Id) terminated prematurely" }
    }
    Wait-Success (Start-Fixture DnsSmoke) 30
    Wait-Success (Start-Fixture StallSmoke) 30
    Wait-Success (Start-Fixture UdpSmoke) 45
    Wait-Success (Start-Fixture PoolSmoke) 30
    Wait-Success (Start-Fixture RuleSmoke) 20
    Wait-Success (Start-Fixture WorkerSmoke) 15
    Wait-Success (Start-Fixture SwitchSmoke) 15
    Wait-Success (Start-Fixture LatencySmoke) 25
}
