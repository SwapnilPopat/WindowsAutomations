<#
.SYNOPSIS
    Wrapper script that runs CheckUpdates.ps1 as Administrator and then upgrades packages with winget.
#>

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    # Re-run as Administrator
    $scriptPath = $PSCommandPath
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`"" -Verb RunAs
    exit
}

# Run CheckUpdates.ps1
Write-Host "Running CheckUpdates.ps1..." -ForegroundColor Cyan
& "$PSScriptRoot\CheckUpdates.ps1"

# After CheckUpdates completes, run winget upgrade
Write-Host "`n=== Running winget upgrade ===" -ForegroundColor Cyan
winget upgrade --accept-source-agreements --accept-package-agreements

Write-Host "`nAll update tasks completed." -ForegroundColor Green
