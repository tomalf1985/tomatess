# Builds the Velopack installer + update packages for the Tomatess desktop app.
# Result in .\Releases: Tomatess-win-Setup.exe (installer), Tomatess-<version>-full.nupkg (+ -delta if an
# older release is in .\Releases), releases.win.json, Tomatess-win-Portable.zip.
# Needs Node (npm) and the .NET tool vpk (dotnet tool install -g vpk --version <same as the velopack npm package>).
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$version = (Get-Content package.json -Raw | ConvertFrom-Json).version
$vpk = (Get-Command vpk -ErrorAction SilentlyContinue).Source
if (-not $vpk) { $vpk = Join-Path $env:USERPROFILE '.dotnet\tools\vpk.exe' }

npm run copy-game
if ($LASTEXITCODE -ne 0) { throw 'copy-game failed' }
npx electron-builder --win dir --x64 --publish never
if ($LASTEXITCODE -ne 0) { throw 'electron-builder failed' }

& $vpk pack --packId Tomatess --packVersion $version --packDir dist\win-unpacked --mainExe Tomatess.exe `
  --packTitle Tomatess --packAuthors tomalf1985 --icon build\icon.ico --splashImage ..\logo\icon.png `
  --outputDir Releases
if ($LASTEXITCODE -ne 0) { throw 'vpk pack failed' }
Get-ChildItem Releases | Select-Object Name, @{n='MB';e={[math]::Round($_.Length/1MB,1)}}
