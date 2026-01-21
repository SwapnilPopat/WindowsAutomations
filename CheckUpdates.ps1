<#
.SYNOPSIS
    Checks for available Windows updates and driver updates.
    Asks user whether to install them or skip.
    Logs all actions to a file.
#>

# Ensure script runs as Administrator
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Please run this script as Administrator."
    exit
}

# Create log directory
$LogPath = "$env:ProgramData\DailyUpdateLogs"
if (-not (Test-Path $LogPath)) {
    New-Item -Path $LogPath -ItemType Directory | Out-Null
}
$LogFile = "$LogPath\UpdateCheck_$(Get-Date -Format 'yyyy-MM-dd').txt"

# Install PSWindowsUpdate module if missing
if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
    Install-PackageProvider -Name NuGet -Force -Confirm:$false
    Install-Module -Name PSWindowsUpdate -Force -Confirm:$false
}

Import-Module PSWindowsUpdate

# Step 1: Check for updates (including drivers)
Write-Output "=== Checking for Windows & Driver Updates ===" | Tee-Object -FilePath $LogFile -Append
$Updates = Get-WindowsUpdate -MicrosoftUpdate -IgnoreReboot

if (-not $Updates) {
    Write-Output "No updates available." | Tee-Object -FilePath $LogFile -Append
    exit
}

# Display updates in console and log
$Updates | Format-Table -AutoSize | Tee-Object -FilePath $LogFile -Append

# Step 2: Ask user whether to install
$choice = Read-Host "`nDo you want to install these updates now? (Y/N)"
if ($choice -match '^[Yy]$') {
    Write-Output "`nInstalling updates..." | Tee-Object -FilePath $LogFile -Append

    # Removed restore point creation per request

    # Install updates
    Get-WindowsUpdate -MicrosoftUpdate -AcceptAll -Install -IgnoreReboot | Tee-Object -FilePath $LogFile -Append

    Write-Output "`nUpdates installed. A restart may be required." | Tee-Object -FilePath $LogFile -Append
} else {
    Write-Output "`nSkipped installing updates." | Tee-Object -FilePath $LogFile -Append
}

# Removed display and logging of installed drivers at the end per request

Write-Output "`nProcess completed on $(Get-Date)" | Tee-Object -FilePath $LogFile -Append