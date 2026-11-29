# Removes the 2026-11-29 Grounded mods (UE4SS + orax QoL + Achievement Enabler + AutoPickUp). Run with -DryRun to preview.
param([switch]$DryRun)
$m='C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine'
$targets=@("$m\Binaries\Win64\dwmapi.dll","$m\Binaries\Win64\dwmapi.dll.disabled","$m\Binaries\Win64\ue4ss",
 "$m\Content\Paks\zAchievementEnabler_P.pak","$m\Content\Paks\zAchievementEnabler_P.ucas","$m\Content\Paks\zAchievementEnabler_P.utoc",
 "$m\Content\Paks\AutoPickUp_P.pak","$m\Content\Paks\AutoPickUp_P.ucas","$m\Content\Paks\AutoPickUp_P.utoc")
try { foreach($t in $targets){ if(Test-Path $t){ if($DryRun){"would remove $t"} else { Remove-Item $t -Recurse -Force; "removed $t" } } }; "OK" } catch { "FAILED: $_"; exit 1 }
