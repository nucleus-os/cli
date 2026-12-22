#Requires -Version 7.4
$ErrorActionPreference = 'Stop'
if (-not $IsWindows -or [Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') {
    throw 'Nucleus requires Windows x86_64'
}
$gh = (Get-Command gh -CommandType Application).Source
$dir = [IO.Directory]::CreateTempSubdirectory('nucleus-').FullName
$base = 'https://github.com/nucleus-os/cli/releases'
$file = 'nucleus-windows-amd64.exe'
function Confirm-NucleusProvenance([string]$Path) {
    & $gh attestation verify $Path --bundle "$dir/provenance.json" --repo nucleus-os/nucleus `
        --signer-workflow nucleus-os/nucleus/.github/workflows/cli-candidate.yml `
        --source-ref refs/heads/main --source-digest $revision --deny-self-hosted-runners
    if ($LASTEXITCODE -ne 0) { throw "Unverified Nucleus artifact: $Path" }
}
try {
    $manifest = "$dir/manifest.json"
    Invoke-WebRequest "$base/latest/download/manifest.json" -OutFile $manifest
    $release = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
    $version = [string]$release.version
    $revision = [string]$release.revision
    if ($version -cnotmatch '\Av[0-9]+\.[0-9]+\.[0-9]+\z' -or $revision -cnotmatch '\A[0-9a-f]{40}\z') {
        throw 'Invalid Nucleus release identity'
    }
    Invoke-WebRequest "$base/download/$version/provenance.json" -OutFile "$dir/provenance.json"
    Confirm-NucleusProvenance $manifest
    Invoke-WebRequest "$base/download/$version/$file" -OutFile "$dir/$file"
    Confirm-NucleusProvenance "$dir/$file"
    $expected = @($release.artifacts | Where-Object file -CEQ $file)
    if ($expected.Count -ne 1 -or $expected[0].sha256 -ne (Get-FileHash "$dir/$file").Hash) {
        throw 'Nucleus executable checksum mismatch'
    }
    $pin = (Get-FileHash $manifest).Hash.ToLowerInvariant()
    & "$dir/$file" install --manifest $manifest --sha256 $pin
    if ($LASTEXITCODE -ne 0) { throw 'Nucleus installation failed' }
} finally {
    Remove-Item -LiteralPath $dir -Recurse -Force
}
