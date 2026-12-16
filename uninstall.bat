@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$ErrorActionPreference = 'Stop';" ^
"$marker = '.installed-by-dgr-kikuri-mod';" ^
"function Find-GameDir {" ^
"  $roots = @();" ^
"  foreach ($k in @('HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam')) {" ^
"    if (Test-Path $k) { $p = (Get-ItemProperty $k -ErrorAction SilentlyContinue).SteamPath; if ($p) { $roots += $p }; $p2 = (Get-ItemProperty $k -ErrorAction SilentlyContinue).InstallPath; if ($p2) { $roots += $p2 } }" ^
"  }" ^
"  $roots += @('C:\Program Files (x86)\Steam','C:\Program Files\Steam');" ^
"  $libs = @();" ^
"  foreach ($r in ($roots | Select-Object -Unique)) {" ^
"    if (Test-Path $r) {" ^
"      $libs += $r;" ^
"      $vdf = Join-Path $r 'steamapps\libraryfolders.vdf';" ^
"      if (Test-Path $vdf) {" ^
"        foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '\"path\"\s+\"([^\"]+)\"')) { $libs += ($m.Groups[1].Value -replace '\\\\','\') }" ^
"      }" ^
"    }" ^
"  }" ^
"  foreach ($l in ($libs | Select-Object -Unique)) {" ^
"    $g = Join-Path $l 'steamapps\common\PUKEY_GODDESS_SHOT_TRICK';" ^
"    if (Test-Path (Join-Path $g 'PUKEY_GODDESS_SHOT_TRICK\Content\Paks')) { return $g }" ^
"  }" ^
"  return $null" ^
"}" ^
"$gameDir = $args[0]; if (-not $gameDir) { $gameDir = Find-GameDir };" ^
"if (-not $gameDir) { $gameDir = Read-Host 'Enter path to PUKEY_GODDESS_SHOT_TRICK folder' };" ^
"if (Test-Path (Join-Path $gameDir 'PUKEY_GODDESS_SHOT_TRICK\Content\Paks')) { $inner = Join-Path $gameDir 'PUKEY_GODDESS_SHOT_TRICK' } elseif (Test-Path (Join-Path $gameDir 'Content\Paks')) { $inner = $gameDir } else { throw ('Could not find Content\Paks under ' + $gameDir) };" ^
"$paks = Join-Path $inner 'Content\Paks'; $bin = Join-Path $inner 'Binaries\Win64'; $modsDir = Join-Path $bin 'ue4ss\Mods';" ^
"foreach ($ext in @('pak','ucas','utoc')) { $f = Join-Path $paks ('PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.' + $ext); if (Test-Path $f) { Remove-Item $f -Force } };" ^
"Write-Host ('Removed Unreal patch files from ' + $paks);" ^
"foreach ($m in @('KikuriSelection','KikuriDialogue')) { $d = Join-Path $modsDir $m; if (Test-Path $d) { Remove-Item $d -Recurse -Force } };" ^
"Write-Host 'Removed KikuriSelection and KikuriDialogue Lua mods';" ^
"if (Test-Path (Join-Path $bin ('ue4ss\' + $marker))) {" ^
"  Remove-Item (Join-Path $bin 'ue4ss') -Recurse -Force -ErrorAction SilentlyContinue;" ^
"  Remove-Item (Join-Path $bin 'dwmapi.dll') -Force -ErrorAction SilentlyContinue;" ^
"  Write-Host 'Removed UE4SS (installed by this mod)';" ^
"} elseif (Test-Path (Join-Path $bin 'ue4ss')) { Write-Host 'Kept pre-existing UE4SS installation intact.' };" ^
"Write-Host 'Done! Game restored to vanilla state.';" -- "%~1"
pause
