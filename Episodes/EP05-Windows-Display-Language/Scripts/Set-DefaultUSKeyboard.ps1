<#
.SYNOPSIS
Adds US input if needed and sets it as the current user's default.
.DESCRIPTION
Run manually as the affected user or as a user logon script. Existing language
entries and input tips are retained. Capture the pre-change state for rollback.
.EXAMPLE
.\Set-DefaultUSKeyboard.ps1 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne 'Win32NT') { throw 'Windows is required.' }
if ([Security.Principal.WindowsIdentity]::GetCurrent().IsSystem) { throw 'Run as the affected user.' }
Get-Command Get-WinUserLanguageList, New-WinUserLanguageList, Set-WinUserLanguageList,
    Get-WinDefaultInputMethodOverride, Set-WinDefaultInputMethodOverride -ErrorAction Stop | Out-Null
$usTip = '0409:00000409'
$languages = Get-WinUserLanguageList
$existing = @{}
foreach ($entry in $languages) { $existing[$entry.LanguageTag] = @($entry.InputMethodTips) }
$needsLayout = $usTip -notin @($languages | ForEach-Object { $_.InputMethodTips })
$previous = Get-WinDefaultInputMethodOverride
$previousTip = if ($previous -is [string]) { $previous } elseif ($previous) { $previous.InputMethodTip }
Write-Verbose "Previous default input override: $previousTip (empty means automatic)."
if (-not $needsLayout -and $previousTip -eq $usTip) { return }

if ($PSCmdlet.ShouldProcess('Current user', 'Add US input when needed and set it as the default')) {
    if ($needsLayout) {
        $english = $languages | Where-Object LanguageTag -eq 'en-US' | Select-Object -First 1
        if ($english) {
            $english.InputMethodTips.Add($usTip)
        } else {
            $english = (New-WinUserLanguageList -Language 'en-US')[0]
            $languages.Add($english)
        }
        Set-WinUserLanguageList -LanguageList $languages -Force
    }
    Set-WinDefaultInputMethodOverride -InputTip $usTip
    $current = Get-WinUserLanguageList
    $override = Get-WinDefaultInputMethodOverride
    $tip = if ($override -is [string]) { $override } elseif ($override) { $override.InputMethodTip }
    if ($tip -ne $usTip -or $usTip -notin @($current | ForEach-Object { $_.InputMethodTips })) {
        throw 'US input or its default override could not be verified.'
    }
    foreach ($tag in $existing.Keys) {
        $entry = $current | Where-Object LanguageTag -eq $tag | Select-Object -First 1
        if (-not $entry) { throw "Pre-existing language not found after change: $tag" }
        foreach ($originalTip in $existing[$tag]) {
            if ($originalTip -notin $entry.InputMethodTips) { throw "Pre-existing input tip not found: $originalTip" }
        }
    }
    Write-Output 'US keyboard is the default for this user. Existing input tips were retained.'
}
