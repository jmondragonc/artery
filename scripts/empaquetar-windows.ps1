# empaquetar-windows.ps1 <ejecutable> <carpeta de salida>
# Crea el .zip portátil y el instalador, con rclone dentro. Sin firma de desarrollador.
param([Parameter(Mandatory)][string]$Exe, [Parameter(Mandatory)][string]$Salida)
$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true
$Exe = (Resolve-Path $Exe).Path
$Salida = (New-Item -ItemType Directory -Force $Salida).FullName
Set-Location (Split-Path $PSScriptRoot)
$version = (Get-Content VERSION).Trim()
$dir = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
$app = (New-Item -ItemType Directory "$dir\Artery").FullName

$paquete = "rclone-v1.76.1-windows-amd64"
curl.exe -fsSL --retry 3 -o "$dir\rclone.zip" "https://downloads.rclone.org/v1.76.1/$paquete.zip"
$suma = (Select-String -Path recursos\rclone.sha256 -SimpleMatch "$paquete.zip").Line.Split(" ")[0]
if (-not $suma -or (Get-FileHash "$dir\rclone.zip").Hash -ne $suma) { throw "SHA-256 de rclone incorrecto" }
Expand-Archive "$dir\rclone.zip" "$dir\rclone"

Copy-Item $Exe "$app\artery.exe"
python scripts\icono-windows.py "$app\artery.exe" recursos\artery.ico
Copy-Item "$dir\rclone\$paquete\rclone.exe" $app
Copy-Item -Recurse recursos\licencias "$app\licenses"
Copy-Item LICENSE "$app\licenses\Artery.txt"

Compress-Archive $app "$Salida\Artery-$version-windows-x64-portable.zip" -Force
$iscc = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe"
& $iscc /Q "/DVersion=$version" "/DOrigen=$app" "/DSalida=$Salida" recursos\artery.iss
Remove-Item -Recurse -Force $dir
Get-ChildItem $Salida
