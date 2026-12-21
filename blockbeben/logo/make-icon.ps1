# Renders icon.svg to icon.png (256 px, transparent) with headless Edge and wraps it as icon.ico.
# Copies the .ico to the Electron build folder and the mini-installer's dist folder.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$png = Join-Path $here 'icon.png'
$tmp = Join-Path $env:TEMP ('tomatess-icon-' + [guid]::NewGuid())
New-Item -ItemType Directory $tmp | Out-Null
$page = Join-Path $tmp 'icon.html'
$svg = Get-Content (Join-Path $here 'icon.svg') -Raw -Encoding utf8
Set-Content $page "<!DOCTYPE html><html><body style='margin:0;background:transparent'>$svg</body></html>" -Encoding utf8
if (Test-Path $png) { Remove-Item $png }
$p = Start-Process $edge -ArgumentList @('--headless', '--disable-gpu', '--hide-scrollbars', "--user-data-dir=$tmp\data",
    '--default-background-color=00000000', '--window-size=256,256', "--screenshot=$png", ([Uri]$page).AbsoluteUri) -PassThru -Wait
for ($i = 0; $i -lt 20 -and -not (Test-Path $png); $i++) { Start-Sleep -Milliseconds 300 }
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if (-not (Test-Path $png)) { throw 'Edge did not write icon.png' }

$bytes = [IO.File]::ReadAllBytes($png)
$ms = New-Object IO.MemoryStream
$w = New-Object IO.BinaryWriter $ms
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]1)
$w.Write([byte]0); $w.Write([byte]0); $w.Write([byte]0); $w.Write([byte]0)
$w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$bytes.Length); $w.Write([uint32]22)
$w.Write($bytes); $w.Flush()
$ico = Join-Path $here 'icon.ico'
[IO.File]::WriteAllBytes($ico, $ms.ToArray())
$root = Split-Path -Parent $here
Copy-Item $ico (Join-Path $root 'electron\build\icon.ico') -Force
"icon.png + icon.ico written"
