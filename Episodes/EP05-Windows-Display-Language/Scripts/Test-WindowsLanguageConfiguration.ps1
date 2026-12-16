<#
.SYNOPSIS
Reads language, keyboard and selected machine policy settings.
.DESCRIPTION
Run as the affected user for meaningful user results. An elevated shell can
read additional device inventory. Optional GPResult reads applied policy data.
.EXAMPLE
.\Test-WindowsLanguageConfiguration.ps1 -GroupPolicy
#>
[CmdletBinding()]
param([switch]$GroupPolicy)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne 'Win32NT') { throw 'Windows is required.' }
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
Write-Output "Current context: $($identity.Name)"
if ($identity.IsSystem) { Write-Warning 'User settings below belong to SYSTEM.' }
$probes = [ordered]@{
    'Display language override' = { Get-WinUILanguageOverride }
    'Current session UI culture' = { Get-UICulture }
    'Current user input profiles' = { Get-WinUserLanguageList | Select-Object LanguageTag, InputMethodTips }
    'Default user input override' = { Get-WinDefaultInputMethodOverride }
    'Regional format' = { Get-Culture }
    'System locale' = { Get-WinSystemLocale }
    'Installed languages (when available)' = { Get-InstalledLanguage }
    'Legacy welcome-screen Preload' = { Get-ItemProperty -LiteralPath 'Registry::HKEY_USERS\.DEFAULT\Keyboard Layout\Preload' }
    'Machine UI policy values' = {
        Get-ItemProperty -LiteralPath 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\MUI\Settings' |
            Select-Object PreferredUILanguages, MachineUILock
    }
}
foreach ($label in $probes.Keys) {
    Write-Output "`n$label"
    try {
        $result = & $probes[$label]
        if ($null -eq $result) { Write-Output '(No explicit value)' } else { $result }
    } catch {
        Write-Warning "Unavailable or inaccessible: $($_.Exception.Message)"
    }
}
if ($GroupPolicy) {
    & gpresult.exe /r
    if ($LASTEXITCODE -ne 0) { Write-Warning 'GPResult could not report all scopes. Check the session and permissions.' }
}
