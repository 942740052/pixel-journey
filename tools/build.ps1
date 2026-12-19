param([string]$AuthorRoot)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$files='00_platform','01_catalog','02_encounter','03_roam','04_controls','05_save'
$logic=($files|ForEach-Object {Get-Content "$root/src/$_.lua" -Raw -Encoding utf8}) -join "`n"
$panel=Get-Content "$root/src/Panel.lua" -Raw -Encoding utf8
$enc=[System.Text.UTF8Encoding]::new($false)
[io.file]::WriteAllText("$root/build/Journey.lua",$logic,$enc)
[io.file]::WriteAllText("$root/build/JourneyPanel.lua",$panel,$enc)
if($AuthorRoot){
 foreach($name in 'Journey','JourneyPanel'){
  $file=Join-Path $AuthorRoot "scripts/$name.lua"
  $header=Get-Content $file -First 2
  if($header[0] -notlike '---@id *' -or $header[1] -ne "---@referenceName $name.lua"){throw "Wrong script target $file"}
 }
 foreach($name in 'Journey','JourneyPanel'){
  $file=Join-Path $AuthorRoot "scripts/$name.lua"
  $header=Get-Content $file -First 2
  [io.file]::WriteAllText($file,($header -join "`n")+"`n"+[io.file]::ReadAllText("$root/build/$name.lua"),$enc)
 }
}
