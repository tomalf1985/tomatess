# Builds dist\Tomatess-Setup.exe (small, Edge-based) from ..\index.html and Blockbeben.cs.
# Needs nothing beyond Windows: it uses the .NET Framework C# compiler that ships with it.
# The icon comes from ..\logo\icon.ico (made by ..\logo\make-icon.ps1).
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$dist = Join-Path $here 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$out = Join-Path $dist 'Tomatess-Setup.exe'
$ico = Join-Path $root 'logo\icon.ico'
$html = Join-Path $root 'index.html'
& $csc /nologo /target:winexe /optimize+ "/out:$out" "/win32icon:$ico" `
    "/resource:$html,index.html" /reference:System.Windows.Forms.dll /reference:System.Drawing.dll `
    (Join-Path $here 'Blockbeben.cs')
if ($LASTEXITCODE -ne 0) { throw "csc failed ($LASTEXITCODE)" }
Get-Item $out | Select-Object FullName, Length
