#Requires -Version 7.3
. "$PSScriptRoot/native-fixtures.ps1"

# A clean sandbox per case. Both fixtures reject a non-empty workspace.
foreach ($case in 'CatalogSmoke','WorkspaceSmoke') {
    Invoke-NativeFixtures {
        wang build-bin "tests/$case.wang" -o (Join-Path $work $case)
        Wait-Success (Start-Fixture $case @('--disposable')) 15
    }
}
