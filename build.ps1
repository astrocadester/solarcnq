# build.ps1 - v20261204-0004
param([string]$Target = '')
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$sets = [ordered]@{
    solarcnqp = @('solarcnqp.bin','99139da1e5b8a52251033de6902b537d3f9ab6bc')
    solarcnqp28 = @('solarcnqp28.bin','90900ec2c1fb9d476db22fd479400a6315230f9f')
    solarcnqp39 = @('solarcnqp39.bin','eba87f0296ff0759eb25a094ea98fd05d9eb91b6')
    solarcnq = @('scnquer.bin','3185285687a1b4f643329bea94cba398e1b3ed4b')
}
if ($Target) {
    $Target = $Target.TrimStart('-')
    if (!$sets.Contains($Target)) { throw "Unknown ROM set: $Target" }
    $targets = @($Target)
} else { $targets = @($sets.Keys) }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zmac = if ($env:ZMAC) { $env:ZMAC } elseif (Test-Path "$PSScriptRoot/tools/zmac.exe") { "$PSScriptRoot/tools/zmac.exe" } else { 'zmac' }
if (!(Test-Path "$PSScriptRoot/HVGLIB.H")) { throw 'Missing HVGLIB.H' }

foreach ($name in $targets) {
    $member,$expected = $sets[$name]
    $out = Join-Path $PSScriptRoot "build/$name"
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    $image = Join-Path $out $member
    $listing = Join-Path $out "$name.lst"
    $archive = Join-Path $PSScriptRoot "roms/$name.zip"
    $rom = Join-Path $PSScriptRoot "roms/$member"
    Write-Host "Solar Conqueror original ROM build - $name"
    Write-Host "[1/4] Prepare output"
    foreach ($file in @($image,$listing,$archive,$rom)) {
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file -Force }
    }
    Write-Host "[2/4] Assemble native Z80 source (zmac v1.3)"
    & $zmac -o $image -x $listing "$PSScriptRoot/src/$name/$name.asm"
    if ($LASTEXITCODE -ne 0) { throw "zmac failed: $name" }
    Write-Host "[3/4] Verify against untouched original cartridge"
    $zip = [IO.Compression.ZipFile]::OpenRead("$PSScriptRoot/roms/original/$name.zip")
    try {
        $entry = $zip.GetEntry($member)
        if ($null -eq $entry) { throw "Missing original member: $member" }
        $stream = $entry.Open()
        try {
            $mem = New-Object IO.MemoryStream
            $stream.CopyTo($mem)
            $original = $mem.ToArray()
            $mem.Dispose()
        } finally { $stream.Dispose() }
    } finally { $zip.Dispose() }
    [IO.File]::WriteAllBytes((Join-Path $out "original.bin"),$original)
    $rebuilt = [IO.File]::ReadAllBytes($image)
    if ($rebuilt.Length -ne 8192 -or $original.Length -ne 8192) { throw "ROM size mismatch" }
    for ($i=0; $i -lt 8192; $i++) {
        if ($original[$i] -ne $rebuilt[$i]) { throw ('Byte mismatch at ${0:X4}' -f (8192+$i)) }
    }
    if ((Get-FileHash -LiteralPath $image -Algorithm SHA1).Hash -ne $expected) { throw 'SHA-1 mismatch' }
    Write-Host "[4/4] Package MAME cartridge ROM set"
    Copy-Item -LiteralPath $image -Destination $rom
    Compress-Archive -LiteralPath $image -DestinationPath $archive
    Write-Host "PASS: original 8192-byte cartridge image, roms/$name.zip"
}
