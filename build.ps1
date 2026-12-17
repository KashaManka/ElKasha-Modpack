param([string]$Version="42.23.0-r1")
$ErrorActionPreference="Stop"
Set-Location $PSScriptRoot
New-Item bin -ItemType Directory -Force | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip=Join-Path $PWD "bin/pack.zip"
if(Test-Path $zip){Remove-Item -LiteralPath $zip}
[IO.Compression.ZipFile]::CreateFromDirectory((Resolve-Path pack).Path,$zip)
$hash=(Get-FileHash $zip).Hash
New-Item updates -ItemType Directory -Force|Out-Null
Copy-Item $zip "updates/$hash.zip"
@($Version,$hash)|Set-Content manifest.txt -Encoding ascii
