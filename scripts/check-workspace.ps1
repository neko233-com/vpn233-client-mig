#Requires -Version 7.3
. "$PSScriptRoot/native-fixtures.ps1"

# Each case owns a new temporary working directory.
foreach ($case in 'CatalogSmoke','WorkspaceSmoke','ProfileFilesSmoke','LocalProfileSmoke','DisplaySmoke','DisplayAppSmoke','ProcessSmoke','ProcessWindowSmoke','TrafficSmoke','NodeTimingSmoke') {
    Invoke-NativeFixtures {
        wang build-bin "tests/$case.wang" -o (Join-Path $work $case)
        Wait-Success (Start-Fixture $case @('--disposable')) 15
    }
}
