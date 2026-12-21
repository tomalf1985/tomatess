# Raises the Tomatess version everywhere it appears, before every update.
#   .\set-version.ps1            -> 1.2.3 becomes 1.2.4 (small change / fix)
#   .\set-version.ps1 -Part minor -> 1.2.3 becomes 1.3.0 (new feature)
#   .\set-version.ps1 -Part major -> 1.2.3 becomes 2.0.0 (big rework)
#   .\set-version.ps1 -Version 1.5.0  -> sets an exact version
# Places: electron/package.json (installer name + app version), index.html (shown in the game),
# desktop/Blockbeben.cs (small installer: file version + version in "Apps & Features").
param([ValidateSet('patch','minor','major')][string]$Part='patch',[string]$Version)
$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$utf8=New-Object Text.UTF8Encoding $false

$pkgPath=Join-Path $root 'electron\package.json'
$pkg=[IO.File]::ReadAllText($pkgPath)
$m=[regex]::Match($pkg,'"version":\s*"(\d+)\.(\d+)\.(\d+)"')
if(-not $m.Success){ throw 'version not found in package.json' }
$old="$($m.Groups[1]).$($m.Groups[2]).$($m.Groups[3])"
if($Version){
  if($Version -notmatch '^\d+\.\d+\.\d+$'){ throw "version must look like 1.2.3" }
  $new=$Version
}else{
  $a=[int]"$($m.Groups[1])";$b=[int]"$($m.Groups[2])";$c=[int]"$($m.Groups[3])"
  switch($Part){ 'major'{$a++;$b=0;$c=0} 'minor'{$b++;$c=0} default{$c++} }
  $new="$a.$b.$c"
}

function Update-File($path,$pattern,$replacement){
  $t=[IO.File]::ReadAllText($path)
  if(-not [regex]::IsMatch($t,$pattern)){ throw "pattern not found in $path : $pattern" }
  [IO.File]::WriteAllText($path,[regex]::Replace($t,$pattern,$replacement),$utf8)
}
Update-File $pkgPath '("version":\s*")\d+\.\d+\.\d+(")' "`${1}$new`${2}"
Update-File (Join-Path $root 'index.html') '(<b id="ver">)[^<]*(</b>)' "`${1}$new`${2}"
$cs=Join-Path $root 'desktop\Blockbeben.cs'
Update-File $cs '(Assembly(File)?Version\(")[\d.]+("\))' "`${1}$new.0`${3}"
Update-File $cs '("DisplayVersion",\s*")[^"]*(")' "`${1}$new`${2}"

# old Electron installers would be easy to send by mistake: keep only the new one
Get-ChildItem (Join-Path $root 'electron\dist') -Filter 'Tomatess-Setup-*.exe*' -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -notlike "Tomatess-Setup-$new.exe*" } | Remove-Item -Force

"$old -> $new"
