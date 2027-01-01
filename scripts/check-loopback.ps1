#Requires -Version 7.3
. "$PSScriptRoot/native-fixtures.ps1"
Invoke-NativeFixtures {
    foreach ($name in 'Main', 'DnsFixture', 'Smoke', 'WorkerSmoke', 'SwitchSmoke', 'ForwardSmoke', 'LatencySmoke', 'UdpSmoke', 'RuleSmoke') {
        $dir = if ($name -eq 'Main') { 'src' } else { 'tests' }
        wang build-bin "$dir/$name.wang" -o (Join-Path $work $name)
    }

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
    Wait-Success (Start-Fixture UdpSmoke) 30
    Wait-Success (Start-Fixture RuleSmoke) 20
    Wait-Success (Start-Fixture WorkerSmoke) 15
    Wait-Success (Start-Fixture SwitchSmoke) 15
    Wait-Success (Start-Fixture LatencySmoke) 25
}
