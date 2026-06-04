# Detectar versión de Windows
$OS = Get-CimInstance Win32_OperatingSystem
$Build = [int](Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuild

Write-Host "Sistema: $($OS.Caption)"
Write-Host "Build: $Build"

# Crear punto de restauración
Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
Checkpoint-Computer -Description "Antes de optimizacion" -RestorePointType MODIFY_SETTINGS

# Reparación del sistema
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow

# Limpieza de temporales
Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue

# Limpieza de componentes
DISM /Online /Cleanup-Image /StartComponentCleanup

# SSD o HDD
$Disk = Get-PhysicalDisk | Select-Object -First 1

if ($Disk.MediaType -eq "SSD") {
    defrag C: /L
}
else {
    defrag C: /O
}