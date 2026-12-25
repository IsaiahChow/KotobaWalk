$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
foreach ($name in @('Kotoba5.exe','Kotoba5_Source.zip')) {
 $parts = @(Get-ChildItem -LiteralPath (Join-Path $dir '下载分片') -Filter "$name.*.part" | Sort-Object Name)
 if (!$parts.Count) { throw "Missing parts: $name" }
 $dest = Join-Path $dir $name
 if (Test-Path -LiteralPath $dest) { Write-Host "Already exists: $name"; continue }
 $stream = [IO.File]::Create($dest + '.tmp')
 try { foreach ($part in $parts) { $bytes = [IO.File]::ReadAllBytes($part.FullName); $stream.Write($bytes,0,$bytes.Length) } } finally { $stream.Dispose() }
 $expected = if ($name -eq 'Kotoba5.exe') {'095493DC7587FFB80A02043ADF84A38BA8767DD66D9638F9758D5E1ADD8A1C0F'} else {'A6CF4A7FBF736A451AB213B016D4A90C0673C1CDE4BED0B76B04DEA66EE7F8DD'}
 if ((Get-FileHash -LiteralPath ($dest + '.tmp') -Algorithm SHA256).Hash -ne $expected) { throw "Hash mismatch: $name" }
 Move-Item -LiteralPath ($dest + '.tmp') -Destination $dest
 Write-Host "Ready: $name"
}
