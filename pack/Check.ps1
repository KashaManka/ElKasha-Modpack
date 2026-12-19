param([Parameter(Mandatory=$true)][string]$SteamApps)
$ErrorActionPreference='Stop'
$w=Join-Path $SteamApps 'workshop\content\108600'
$game=Join-Path $SteamApps 'common\ProjectZomboid'
if(!(Test-Path -LiteralPath $game)){throw 'Choose the steamapps folder containing common\ProjectZomboid'}
$z=Join-Path $env:USERPROFILE 'Zomboid'
$missing=@(Get-Content "$PSScriptRoot\Workshop.txt" | Where-Object {!(Test-Path -LiteralPath (Join-Path $w ($_ -split '=')[-1]))})
"Missing Workshop folders: $($missing.Count) / $(@(Get-Content "$PSScriptRoot\Workshop.txt").Count)"
$missing
$jars=@(Get-Content "$PSScriptRoot\Java.txt"|Where-Object {!(Test-Path -LiteralPath (Join-Path $w $_))})
"Missing Java files: $($jars.Count) / $(@(Get-Content "$PSScriptRoot\Java.txt").Count)"
$jars
foreach($n in 'ZombieBuddy.jar','zbNative.dll'){"$n present: $(Test-Path -LiteralPath (Join-Path $game $n))"}
$root=Join-Path $PSScriptRoot 'mods'
Get-ChildItem -LiteralPath $root -Recurse -File|ForEach-Object {
 $rel=$_.FullName.Substring($root.Length+1)
 if($rel.EndsWith('.hnb')){
  if(!(Test-Path -LiteralPath (Join-Path "$z\mods" $rel.Substring(0,$rel.Length-4)))){"Missing fitted file: $rel"}
  return
 }
 $dest=Join-Path "$z\mods" $rel
 if(!(Test-Path -LiteralPath $dest)){"Missing: $rel"}
 elseif($rel -eq 'default.txt'){
  $expected=@(Select-String -LiteralPath $_.FullName -Pattern '^\s*mod\s*='|ForEach-Object {$_.Line.Trim()})
  $actual=@(Select-String -LiteralPath $dest -Pattern '^\s*mod\s*='|ForEach-Object {$_.Line.Trim()})
  "Profile entries: $($actual.Count) / $($expected.Count). Same order: $(($expected -join '|') -ceq ($actual -join '|'))"
 }elseif((Get-FileHash -LiteralPath $_.FullName).Hash -ne (Get-FileHash -LiteralPath $dest).Hash){"Different: $rel"}
}
