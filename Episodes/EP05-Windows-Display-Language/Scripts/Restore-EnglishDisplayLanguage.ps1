<#
.SYNOPSIS
Sets the current user's Windows display language override to US English.
.DESCRIPTION
Confirm the English (United States) display pack in Settings first. Run as
the affected user in Windows PowerShell. Save work and sign out manually.
.EXAMPLE
.\Restore-EnglishDisplayLanguage.ps1 -EnglishDisplayPackConfirmed -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param([switch]$EnglishDisplayPackConfirmed)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne 'Win32NT') { throw 'Windows is required.' }
if ([Security.Principal.WindowsIdentity]::GetCurrent().IsSystem) { throw 'Run as the affected user.' }
Get-Command Get-WinUILanguageOverride, Set-WinUILanguageOverride -ErrorAction Stop | Out-Null
if (-not $EnglishDisplayPackConfirmed) {
    throw 'Confirm that Settings lists English (United States) as an installed display language, then pass -EnglishDisplayPackConfirmed.'
}
$previous = Get-WinUILanguageOverride
Write-Verbose "Previous display override: $previous (empty means Windows selects it automatically)."
if ($previous.Name -eq 'en-US') { return }
if ($PSCmdlet.ShouldProcess('Current user', 'Set the Windows display language override to en-US')) {
    Set-WinUILanguageOverride -Language en-US
    if ((Get-WinUILanguageOverride).Name -ne 'en-US') {
        throw 'The en-US override could not be verified. Check policies and installed display resources.'
    }
    Write-Output 'Override saved. Save open work and sign out manually to verify the Windows interface.'
}
