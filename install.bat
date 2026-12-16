@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$ErrorActionPreference = 'Stop';" ^
"$scriptDir = '%~dp0'.TrimEnd('\');" ^
"$patchUrl = 'https://github.com/chelij/dgr-kikuri-mod/releases/download/v1.0.0/Kikuri-Endings.zip';" ^
"$ue4ssUrl = 'https://github.com/UE4SS-RE/RE-UE4SS/releases/download/v4.0.0/UE4SS_v4.0.0.zip';" ^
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
"$paks = Join-Path $inner 'Content\Paks'; $bin = Join-Path $inner 'Binaries\Win64';" ^
"$tmp = Join-Path $env:TEMP ('dgr-kikuri-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $tmp | Out-Null;" ^
"try {" ^
"  $localZip = Join-Path $scriptDir 'Kikuri-Endings.zip';" ^
"  if (Test-Path $localZip) { $zip = $localZip } else { $zip = Join-Path $tmp 'Kikuri-Endings.zip'; Write-Host 'Downloading Kikuri-Endings.zip...'; Invoke-WebRequest -Uri $patchUrl -OutFile $zip -UseBasicParsing }" ^
"  $patchDir = Join-Path $tmp 'patch'; Expand-Archive -Path $zip -DestinationPath $patchDir -Force;" ^
"  foreach ($line in (Get-Content (Join-Path $scriptDir 'SHA256SUMS'))) {" ^
"    if ($line -match '^([0-9a-fA-F]{64})\s+(.+)$') {" ^
"      $expected = $matches[1].ToLower(); $name = $matches[2].Trim();" ^
"      $actual = (Get-FileHash (Join-Path $patchDir $name) -Algorithm SHA256).Hash.ToLower();" ^
"      if ($actual -ne $expected) { throw ('SHA256 mismatch for ' + $name) }" ^
"    }" ^
"  }" ^
"  Copy-Item (Join-Path $patchDir 'PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.*') $paks -Force;" ^
"  Write-Host ('Installed 3 Unreal patch files into ' + $paks);" ^
"  if (-not ((Test-Path (Join-Path $bin 'dwmapi.dll')) -and (Test-Path (Join-Path $bin 'ue4ss\UE4SS.dll')))) {" ^
"    $uZip = Join-Path $tmp 'UE4SS.zip'; Write-Host 'Downloading official UE4SS v4.0.0...'; Invoke-WebRequest -Uri $ue4ssUrl -OutFile $uZip -UseBasicParsing;" ^
"    Expand-Archive -Path $uZip -DestinationPath $bin -Force;" ^
"    New-Item -ItemType File -Path (Join-Path $bin ('ue4ss\' + $marker)) -Force | Out-Null;" ^
"    Write-Host ('Installed UE4SS into ' + $bin);" ^
"  } else { Write-Host 'Existing UE4SS installation detected; leaving it intact.' }" ^
"  $modsDir = Join-Path $bin 'ue4ss\Mods'; New-Item -ItemType Directory -Path $modsDir -Force | Out-Null;" ^
"  foreach ($m in @('KikuriSelection','KikuriDialogue')) {" ^
"    $dst = Join-Path $modsDir $m; if (Test-Path $dst) { Remove-Item $dst -Recurse -Force };" ^
"    Copy-Item (Join-Path $scriptDir ('mods\' + $m)) $dst -Recurse -Force;" ^
"  }" ^
"  Write-Host 'Done! Kikuri mod is installed.';" ^
"} finally { if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue } }" -- "%~1"
pause
