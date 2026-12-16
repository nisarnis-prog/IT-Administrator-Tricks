<#
.SYNOPSIS
Optionally reorders the existing legacy welcome-screen Preload list.
.DESCRIPTION
Pilot only. Use 64-bit Windows PowerShell as an administrator or as a SYSTEM
startup script. Requires explicit opt-in. Existing layout IDs and substitutes
are preserved. An export is taken before any change. This registry fallback
does not configure every Windows text service or guarantee the sign-in result.
.EXAMPLE
.\Set-SignInUSKeyboard.ps1 -EnableLegacyRegistryMethod -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param([switch]$EnableLegacyRegistryMethod)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne 'Win32NT') { throw 'Windows is required.' }
if (-not $EnableLegacyRegistryMethod) { throw 'Pilot the official copy method first. Explicit opt-in is required for the legacy fallback.' }
if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { throw 'Use 64-bit Windows PowerShell.' }
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $identity.IsSystem -and -not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'An elevated administrator or SYSTEM is required.'
}
$root = 'Registry::HKEY_USERS\.DEFAULT\Keyboard Layout'
$preload = Join-Path $root 'Preload'
$substitutes = Join-Path $root 'Substitutes'
$us = '00000409'
if (-not (Test-Path "Registry::HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\$us")) {
    throw 'The US keyboard layout is unavailable.'
}
$key = Get-Item -LiteralPath $preload
try {
    $names = @($key.GetValueNames())
    if (-not $names.Count -or @($names | Where-Object { $_ -notmatch '^[1-9][0-9]{0,5}$' }).Count) {
        throw 'Unexpected or empty Preload list. Use manual recovery or the official copy method.'
    }
    $names = @($names | Sort-Object { [int]$_ })
    $before = for ($i = 0; $i -lt $names.Count; $i++) {
        $name = $names[$i]
        $value = $key.GetValue($name)
        if ([int]$name -ne ($i + 1) -or $key.GetValueKind($name) -ne 'String' -or $value -notmatch '^[0-9a-fA-F]{8}$') {
            throw 'Nonstandard Preload values. Review manually without applying changes.'
        }
        [string]$value
    }
    if ($before[0] -eq $us) {
        if (Test-Path $substitutes) {
            $sub = Get-Item -LiteralPath $substitutes
            try { if ($sub.GetValue($us) -and $sub.GetValue($us) -ne $us) { throw 'US is remapped in Substitutes.' } }
            finally { $sub.Close() }
        }
        return
    }
    if (Test-Path $substitutes) {
        $sub = Get-Item -LiteralPath $substitutes
        try { if ($sub.GetValue($us) -and $sub.GetValue($us) -ne $us) { throw 'US is remapped in Substitutes.' } }
        finally { $sub.Close() }
    }
    $after = [Collections.Generic.List[string]]::new()
    $after.Add($us)
    $skip = $true
    foreach ($value in $before) {
        if ($skip -and $value -eq $us) { $skip = $false } else { $after.Add($value) }
    }

    if ($PSCmdlet.ShouldProcess('Welcome-screen legacy Preload list', 'Back up the list and put US first')) {
        $folder = Join-Path $env:SystemRoot 'System32\LogFiles\ITAdministratorTricks\KeyboardBackup'
        New-Item -Path $folder -ItemType Directory -Force | Out-Null
        $stamp = [Guid]::NewGuid().ToString('N')
        $backup = Join-Path $folder "Welcome-Keyboard-$stamp.reg"
        & reg.exe export 'HKU\.DEFAULT\Keyboard Layout' $backup
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $backup)) { throw 'Registry export failed. No registry changes were attempted.' }
        $added = if ($after.Count -gt $names.Count) { [string]$after.Count } else { $null }
        @{
            RegistryExport = $backup
            OriginalPreloadCount = $names.Count
            AppendedValueName = $added
        } | ConvertTo-Json | Set-Content -LiteralPath "$backup.json" -Encoding UTF8

        try {
            for ($i = 0; $i -lt $after.Count; $i++) {
                New-ItemProperty -LiteralPath $preload -Name ([string]($i + 1)) -Value $after[$i] -PropertyType String -Force | Out-Null
            }
            for ($i = 0; $i -lt $after.Count; $i++) {
                if ((Get-ItemPropertyValue -LiteralPath $preload -Name ([string]($i + 1))) -ne $after[$i]) {
                    throw 'Preload verification failed.'
                }
            }
        } catch {
            $failure = $_
            try {
                & reg.exe import $backup
                if ($LASTEXITCODE -ne 0) { throw 'Registry import failed.' }
                if ($added -and (Get-ItemProperty -LiteralPath $preload).PSObject.Properties[$added]) {
                    Remove-ItemProperty -LiteralPath $preload -Name $added
                }
            } catch {
                throw "Apply failed and automatic rollback could not finish. Use the backup at $backup. $($_.Exception.Message)"
            }
            throw "Apply failed and registry changes were rolled back. $($failure.Exception.Message)"
        }
        Write-Output "US is first in legacy Preload. Backup: $backup. Verify at the next planned restart."
    }
} finally { $key.Close() }
