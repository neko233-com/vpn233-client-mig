#Requires -Version 7.3
using namespace System.Security.Cryptography
using namespace System.Security.Cryptography.X509Certificates

# Disposable, uninstalled identity for the isolated native test peer. The caller
# owns the new directory and removes it after the container has stopped.
param([Parameter(Mandatory)][string]$Directory)
$ErrorActionPreference = 'Stop'
$Directory = [IO.Path]::GetFullPath($Directory)
$parent = [IO.DirectoryInfo]::new($Directory).Parent
if (!$parent -or !$parent.Exists -or (Test-Path -LiteralPath $Directory)) {
    throw 'Test certificates require a new directory inside an existing temporary folder.'
}
while ($parent) {
    if (Test-Path -LiteralPath (Join-Path $parent.FullName '.git')) {
        throw 'Test certificates must not be placed in a working tree.'
    }
    $parent = $parent.Parent
}

function New-TestRoot([string]$Subject) {
    $key = [ECDsa]::Create([ECCurve+NamedCurves]::nistP256)
    try {
        $req = [CertificateRequest]::new($Subject, $key, [HashAlgorithmName]::SHA256)
        $req.CertificateExtensions.Add([X509BasicConstraintsExtension]::new($true, $true, 0, $true))
        $req.CertificateExtensions.Add([X509KeyUsageExtension]::new([X509KeyUsageFlags]::KeyCertSign, $true))
        $req.CertificateExtensions.Add([X509SubjectKeyIdentifierExtension]::new($req.PublicKey, $false))
        return $req.CreateSelfSigned($now.AddHours(-1), $now.AddHours(2))
    } finally { $key.Dispose() }
}

$now = [DateTimeOffset]::UtcNow
$root = $other = $leaf = $key = $null
try {
    $root = New-TestRoot 'CN=VPN233 Temporary CA'
    $other = New-TestRoot 'CN=VPN233 Unrelated CA'
    $key = [ECDsa]::Create([ECCurve+NamedCurves]::nistP256)
    $req = [CertificateRequest]::new('CN=localhost', $key, [HashAlgorithmName]::SHA256)
    $san = [SubjectAlternativeNameBuilder]::new()
    $san.AddDnsName('localhost')
    $req.CertificateExtensions.Add($san.Build())
    $req.CertificateExtensions.Add([X509BasicConstraintsExtension]::new($false, $false, 0, $true))
    $req.CertificateExtensions.Add([X509KeyUsageExtension]::new([X509KeyUsageFlags]::DigitalSignature, $true))
    $eku = [OidCollection]::new()
    [void]$eku.Add([Oid]::new('1.3.6.1.5.5.7.3.1'))
    $req.CertificateExtensions.Add([X509EnhancedKeyUsageExtension]::new($eku, $false))
    $serial = [RandomNumberGenerator]::GetBytes(16)
    $leaf = $req.Create($root, $now.AddMinutes(-30), $now.AddHours(1), $serial)

    New-Item -ItemType Directory -Path $Directory | Out-Null
    if (!$IsWindows) {
        [IO.File]::SetUnixFileMode($Directory, [IO.UnixFileMode]::UserRead -bor [IO.UnixFileMode]::UserWrite -bor [IO.UnixFileMode]::UserExecute)
    }
    [IO.File]::WriteAllBytes((Join-Path $Directory 'ca.der'), $root.RawData)
    [IO.File]::WriteAllBytes((Join-Path $Directory 'other.der'), $other.RawData)
    [IO.File]::WriteAllBytes((Join-Path $Directory 'server.der'), $leaf.RawData)
    [IO.File]::WriteAllBytes((Join-Path $Directory 'server.key'), $key.ExportPkcs8PrivateKey())
} finally {
    foreach ($asset in $leaf, $key, $other, $root) { if ($asset) { $asset.Dispose() } }
}
