[CmdletBinding()]
param(
    [string]$Source = (Join-Path $PSScriptRoot 'WinFD_b627.exe'),
    [string]$Destination
)
$ErrorActionPreference = 'Stop'
function Get-BytesHash([byte[]]$Bytes) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
}
function Convert-Hex([string]$Hex) {
    if (($Hex.Length % 2) -ne 0) { throw 'Invalid patch hex length.' }
    $result = New-Object byte[] ($Hex.Length / 2)
    for ($i = 0; $i -lt $result.Length; $i++) {
        $result[$i] = [Convert]::ToByte($Hex.Substring($i * 2, 2), 16)
    }
    return ,$result
}
try {
    $sourcePath = (Resolve-Path -LiteralPath $Source).ProviderPath
    if (!$Destination) {
        $Destination = Join-Path ([IO.Path]::GetDirectoryName($sourcePath)) 'WinFD_b627-patched-r5.exe'
    }
    $destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
    $patch = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'patch.json') -Raw | ConvertFrom-Json
    [byte[]]$bytes = [IO.File]::ReadAllBytes($sourcePath)
    if ($bytes.Length -ne $patch.source_length -or (Get-BytesHash $bytes) -ne $patch.source_sha256) {
        throw 'Source does not match the supported original WinFD beta 627. No output was written.'
    }
    foreach ($change in $patch.changes) {
        [byte[]]$before = Convert-Hex $change.before
        [byte[]]$after = Convert-Hex $change.after
        $offset = [int]$change.offset
        if ($offset -lt 0 -or $offset + $before.Length -gt $bytes.Length -or $before.Length -ne $after.Length) {
            throw 'Invalid patch bounds.'
        }
        for ($i = 0; $i -lt $before.Length; $i++) {
            if ($bytes[$offset + $i] -ne $before[$i]) { throw 'Patch precondition failed.' }
        }
        [Array]::Copy($after, 0, $bytes, $offset, $after.Length)
    }
    [byte[]]$tail = Convert-Hex $patch.append
    if ($bytes.Length + $tail.Length -ne $patch.result_length) { throw 'Invalid result length.' }
    [byte[]]$combined = New-Object byte[] ([int]$patch.result_length)
    [Array]::Copy($bytes, 0, $combined, 0, $bytes.Length)
    [Array]::Copy($tail, 0, $combined, $bytes.Length, $tail.Length)
    $bytes = $combined
    if ((Get-BytesHash $bytes) -ne $patch.result_sha256) { throw 'Patched checksum mismatch.' }
    # CreateNew also prevents overwriting the source or any existing output.
    $stream = [IO.File]::Open($destinationPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        $stream.Write($bytes, 0, $bytes.Length)
        $stream.Flush()
    } finally { $stream.Dispose() }
    if ((Get-FileHash -LiteralPath $destinationPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $patch.result_sha256) {
        throw 'Output verification failed.'
    }
    Write-Host "Created: $destinationPath"
    Write-Host "SHA256: $($patch.result_sha256)"
} catch {
    Write-Error $_
    exit 1
}
