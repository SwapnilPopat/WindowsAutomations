<#
.SYNOPSIS
    Sets PowerShell as the default program for .ps1 files
#>

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "This script requires Administrator privileges. Re-launching..." -ForegroundColor Yellow
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Write-Host "Setting PowerShell as default program for .ps1 files..." -ForegroundColor Cyan

# Set file association for .ps1 to PowerShell
cmd.exe /c assoc .ps1=PowerShellScript
cmd.exe /c 'ftype PowerShellScript=powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%%1" %%*'

Write-Host "✓ PowerShell is now set as the default program for .ps1 files" -ForegroundColor Green
Write-Host ""
Write-Host "You can now double-click .ps1 files to run them with PowerShell." -ForegroundColor Green
