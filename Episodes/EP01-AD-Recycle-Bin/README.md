<div align="center">

# EP01 - Active Directory Recycle Bin

### Recover Accidentally Deleted AD User Accounts

![Windows Server](https://img.shields.io/badge/Windows%20Server-2016%20%7C%202019%20%7C%202022%20%7C%202025-0078D4?style=for-the-badge)
![Active Directory](https://img.shields.io/badge/Active%20Directory-Recycle%20Bin-16A34A?style=for-the-badge)
![Level](https://img.shields.io/badge/Level-Beginner-FF9800?style=for-the-badge)

**IT Tricks in 30 Seconds | Episode 01**

</div>

[Back to Episode Library](../../README.md)

---

## Table of Contents

1. [What Is Active Directory Recycle Bin?](#1-what-is-active-directory-recycle-bin)
2. [What Can Be Recovered?](#2-what-can-be-recovered)
3. [Prerequisites](#3-prerequisites)
4. [Check Whether Recycle Bin Is Enabled](#4-check-whether-recycle-bin-is-enabled)
5. [Enable Recycle Bin Using GUI](#5-enable-recycle-bin-using-gui)
6. [Enable Recycle Bin Using PowerShell](#6-enable-recycle-bin-using-powershell)
7. [Create a Test User](#7-create-a-test-user)
8. [Restore a Deleted User Using GUI](#8-restore-a-deleted-user-using-gui)
9. [Restore a Deleted User Using PowerShell](#9-restore-a-deleted-user-using-powershell)
10. [Verify the Restored Account](#10-verify-the-restored-account)
11. [Deleted Object Retention](#11-deleted-object-retention)
12. [Troubleshooting](#12-troubleshooting)
13. [Best Practices](#13-best-practices)
14. [Official References](#14-official-references)

---

## 1. What Is Active Directory Recycle Bin?

Active Directory Recycle Bin is a forest-wide feature of Active Directory Domain Services that helps administrators recover accidentally deleted directory objects.

For example, if an employee account is deleted accidentally, an administrator can recover the account without manually recreating it, provided the feature was enabled before deletion and the object remains recoverable.

This helps reduce administrative effort, service disruption and identity recovery time.

> [!IMPORTANT]
> Active Directory Recycle Bin must be enabled before the object is deleted. Enabling it afterwards will not make previously deleted objects recoverable through this feature.

---

## 2. What Can Be Recovered?

| Object or Attribute | Recovery |
|---|---|
| User accounts | Supported |
| Computer accounts | Supported |
| Security groups | Supported |
| Organizational Units | Supported |
| Original SID | Preserved |
| User attributes | Preserved |
| Group memberships | Preserved |
| Original object location | Normally restored |
| Existing SID-based resource permissions | Can be regained if the original ACL entries remain |

Recycle Bin restores directory objects. It does not restore deleted files, mailboxes, application data or external permissions that have been independently removed.

---

## 3. Prerequisites

Before enabling Active Directory Recycle Bin:

- An operational Active Directory Domain Services environment.
- Forest and domain functional levels of Windows Server 2008 R2 or later.
- Appropriate administrative permissions.
- Enterprise Admin authorization for the forest-wide activation.
- Active Directory Administrative Center or the Active Directory PowerShell module.
- Healthy domain controller replication.
- A current, verified Active Directory backup.
- Approved change management for production environments.

> [!CAUTION]
> Enabling Active Directory Recycle Bin is irreversible and affects the entire forest. It cannot be disabled afterwards.

---

## 4. Check Whether Recycle Bin Is Enabled

### Method A - Graphical Interface

1. Sign in to a domain controller or authorized management computer.
2. Open Server Manager.
3. Select Tools.
4. Open Active Directory Administrative Center.
5. Select your domain.
6. Inspect the Tasks pane.

If Enable Recycle Bin is available, the feature may not yet be enabled.

If the option is unavailable, verify its status using PowerShell because insufficient permissions can also affect the availability of administrative actions.

### Method B - PowerShell

Open an elevated PowerShell window:

```powershell
Import-Module ActiveDirectory

Get-ADOptionalFeature -Identity "Recycle Bin Feature" |
    Select-Object Name, EnabledScopes
```

### Interpret the result

- EnabledScopes contains a forest configuration scope: Enabled.
- EnabledScopes is empty: Not enabled.

For a simplified status:

```powershell
$Feature = Get-ADOptionalFeature -Identity "Recycle Bin Feature"

if ($Feature.EnabledScopes.Count -gt 0) {
    Write-Host "AD Recycle Bin is ENABLED" -ForegroundColor Green
}
else {
    Write-Host "AD Recycle Bin is NOT ENABLED" -ForegroundColor Yellow
}
```

### Check functional levels

```powershell
Get-ADForest | Select-Object Name, ForestMode

Get-ADDomain | Select-Object DNSRoot, DomainMode
```

### Check replication health

```powershell
repadmin /replsummary
```

Resolve replication failures before making a forest-wide configuration change.

---

## 5. Enable Recycle Bin Using GUI

### Step 1 - Open Server Manager

Sign in using an appropriately authorized administrative account and open Server Manager.

### Step 2 - Open AD Administrative Center

Navigate to:

Server Manager > Tools > Active Directory Administrative Center

Alternatively, press Windows + R and enter:

```text
dsac.exe
```

### Step 3 - Select Your Domain

Select the appropriate domain in the left navigation pane.

If required, use Manage > Add Navigation Nodes to locate the correct domain.

### Step 4 - Enable Recycle Bin

In the Tasks pane on the right, select Enable Recycle Bin.

### Step 5 - Review the Warning

Read the confirmation message carefully.

Proceed only after receiving authorization for this permanent forest-wide change.

### Step 6 - Confirm and Refresh

Confirm the activation and acknowledge the refresh message.

Press F5 to refresh Active Directory Administrative Center.

### Step 7 - Verify Activation

Allow sufficient time for replication across the forest.

Confirm the feature status using:

```powershell
Get-ADOptionalFeature -Identity "Recycle Bin Feature" |
    Select-Object Name, EnabledScopes
```

The Deleted Objects container should become available in AD Administrative Center when activation and replication are complete.

---

## 6. Enable Recycle Bin Using PowerShell

> [!WARNING]
> This section changes the Active Directory forest configuration. Do not execute it merely to check the feature status.

### Step 1 - Identify the Forest

```powershell
Import-Module ActiveDirectory

$Forest = Get-ADForest

$Forest | Select-Object Name, ForestMode, RootDomain
```

### Step 2 - Preview the Activation

```powershell
Enable-ADOptionalFeature `
    -Identity "Recycle Bin Feature" `
    -Scope ForestOrConfigurationSet `
    -Target $Forest.RootDomain `
    -WhatIf
```

### Step 3 - Enable the Feature

After reviewing the target forest and obtaining authorization:

```powershell
Enable-ADOptionalFeature `
    -Identity "Recycle Bin Feature" `
    -Scope ForestOrConfigurationSet `
    -Target $Forest.RootDomain `
    -Confirm
```

### Step 4 - Verify

```powershell
Get-ADOptionalFeature -Identity "Recycle Bin Feature" |
    Format-List Name, EnabledScopes
```

Check replication again:

```powershell
repadmin /replsummary
```

---

## 7. Create a Test User

Perform this exercise in an isolated lab environment.

Do not delete an actual employee account to test recovery.

### Step 1 - Open Active Directory Users and Computers

Navigate to:

Server Manager > Tools > Active Directory Users and Computers

Alternatively:

```text
dsa.msc
```

### Step 2 - Create a Test Account

Create a dedicated test OU and a temporary user account.

Example:

| Property | Example |
|---|---|
| Domain | contoso.com |
| OU | RecycleBin-Lab |
| Display Name | John Smith Test |
| Username | recyclebin-test01 |

### Step 3 - Assign Test Group Membership

Add the test account to a non-privileged lab security group.

Never assign production or administrative permissions merely for this test.

### Step 4 - Record the Original Account Details

```powershell
Get-ADUser -Identity "recyclebin-test01" `
    -Properties MemberOf |
    Select-Object Name, SamAccountName, SID,
        ObjectGUID, DistinguishedName, MemberOf
```

Record the SID, ObjectGUID, OU location and group memberships for comparison after recovery.

### Step 5 - Delete the Test User

In Active Directory Users and Computers:

1. Locate the dedicated test account.
2. Right-click the account.
3. Select Delete.
4. Verify that the selected object is the lab account.
5. Confirm the deletion.

---

## 8. Restore a Deleted User Using GUI

### Step 1 - Open AD Administrative Center

Navigate to:

Server Manager > Tools > Active Directory Administrative Center

### Step 2 - Open Deleted Objects

Select the correct domain and open its Deleted Objects container.

### Step 3 - Locate the Deleted Account

Find the test account using its name, deletion information and previous location.

Verify that you are restoring the intended account.

### Step 4 - Restore the Account

Select the account.

In the Tasks pane, choose Restore.

### Restore vs Restore To

| Option | Purpose |
|---|---|
| Restore | Restore to the original parent location |
| Restore To | Restore to a different existing container or OU |

If the original OU no longer exists, restore the parent OU first or choose an appropriate existing destination using Restore To.

### Step 5 - Refresh and Verify

Open Active Directory Users and Computers.

Navigate to the original OU and verify that the account has returned.

---

## 9. Restore a Deleted User Using PowerShell

### Step 1 - Find Recoverable Deleted Users

```powershell
Import-Module ActiveDirectory

Get-ADObject `
    -Filter 'isDeleted -eq $true -and ObjectClass -eq "user"' `
    -IncludeDeletedObjects `
    -Properties lastKnownParent, whenChanged,
        isRecycled, msDS-LastKnownRDN |
    Where-Object { $_.isRecycled -ne $true } |
    Select-Object Name, ObjectGUID,
        lastKnownParent, whenChanged
```

Note that whenChanged is the last modification time and is not guaranteed to represent the exact deletion timestamp.

### Step 2 - Identify the Correct Object

Copy the ObjectGUID of the intended deleted account.

Do not restore objects using a broad wildcard or bulk pipeline without reviewing the results.

### Step 3 - Enter the Object GUID

```powershell
$ObjectGUID = [guid](Read-Host "Enter the deleted user ObjectGUID")

$DeletedUser = Get-ADObject `
    -Identity $ObjectGUID `
    -IncludeDeletedObjects `
    -Properties isDeleted, isRecycled, lastKnownParent

if (
    $DeletedUser.ObjectClass -ne "user" -or
    $DeletedUser.isDeleted -ne $true -or
    $DeletedUser.isRecycled -eq $true
) {
    throw "The selected object is not a recoverable deleted user."
}

$DeletedUser |
    Format-List Name, ObjectGUID,
        isDeleted, isRecycled, lastKnownParent
```

### Step 4 - Preview the Restore

```powershell
Restore-ADObject -Identity $ObjectGUID -WhatIf
```

### Step 5 - Restore the User

```powershell
Restore-ADObject -Identity $ObjectGUID -Confirm
```

### Optional - Restore to Another OU

Use this method instead of the previous restore command when the original OU is unavailable.

Replace the example OU with an existing destination in the correct domain.

```powershell
$TargetOU = "OU=RecycleBin-Lab,DC=contoso,DC=com"

Get-ADOrganizationalUnit -Identity $TargetOU

Restore-ADObject `
    -Identity $ObjectGUID `
    -TargetPath $TargetOU `
    -WhatIf
```

After validating the destination:

```powershell
Restore-ADObject `
    -Identity $ObjectGUID `
    -TargetPath $TargetOU `
    -Confirm
```

---

## 10. Verify the Restored Account

### Verify Using GUI

1. Open Active Directory Users and Computers.
2. Locate the restored account.
3. Open Properties.
4. Check the General tab.
5. Check the Account tab.
6. Check the Member Of tab.
7. Confirm the expected account status.

### Verify Using PowerShell

```powershell
Get-ADUser -Identity "recyclebin-test01" `
    -Properties MemberOf |
    Format-List Name, SamAccountName, Enabled,
        SID, ObjectGUID, DistinguishedName, MemberOf
```

### Verify Group Memberships

```powershell
Get-ADPrincipalGroupMembership `
    -Identity "recyclebin-test01" |
    Select-Object Name, GroupCategory, GroupScope
```

Compare the results with the information recorded before deletion.

Confirm:

- The original SID is preserved.
- The ObjectGUID is unchanged.
- The expected group memberships are present.
- The account is located in the intended OU.
- Replication is healthy.
- Authorized access works as expected.

For hybrid environments, separately verify Microsoft Entra synchronization, cloud identity state and application access.

---

## 11. Deleted Object Retention

Deleted objects are not recoverable indefinitely.

The recovery window depends on the forest configuration.

### Check Retention Settings

```powershell
$RootDSE = Get-ADRootDSE

$DirectoryServiceDN = "CN=Directory Service,CN=Windows NT,CN=Services,$($RootDSE.configurationNamingContext)"

Get-ADObject `
    -Identity $DirectoryServiceDN `
    -Properties tombstoneLifetime, msDS-DeletedObjectLifetime |
    Select-Object tombstoneLifetime, msDS-DeletedObjectLifetime
```

### Understand the Results

| Setting | Purpose |
|---|---|
| tombstoneLifetime | Directory tombstone retention period |
| msDS-DeletedObjectLifetime | Recoverable deleted-object retention period |

If msDS-DeletedObjectLifetime is not explicitly configured, it inherits the effective tombstone lifetime.

For example, if tombstoneLifetime is 180 and msDS-DeletedObjectLifetime is empty, the effective deleted-object lifetime is 180 days.

If both attributes are unset, investigate the applicable effective defaults rather than assuming a 180-day retention period.

After the recoverable period expires, the object may enter the recycled state and can no longer be recovered using the normal Recycle Bin restore procedure.

---

## 12. Troubleshooting

| Problem | Possible Cause | Recommended Action |
|---|---|---|
| Enable Recycle Bin is unavailable | Already enabled or insufficient permissions | Check EnabledScopes and authorization |
| Deleted Objects is missing | Feature disabled, replication delay or wrong domain | Verify activation, domain and replication |
| Deleted user is not listed | Deleted before activation, expired retention or wrong domain | Verify deletion history and search the correct domain |
| Restore fails | Insufficient permissions | Review delegated recovery permissions |
| Original OU is missing | Parent container was deleted | Restore parent first or use Restore To |
| Name conflict | An object already exists with the same name | Investigate the conflict before recovery |
| Group memberships appear incomplete | Related groups were deleted or replication is pending | Verify group existence and replication |
| Cloud access is not restored | Separate cloud identity or synchronization issue | Check Entra Connect and cloud object state |

### If Recycle Bin Was Not Enabled

Do not assume enabling the feature now will recover the previously deleted account.

Consult your organization's Active Directory backup and recovery procedures.

An authorized administrator may need to evaluate a supported authoritative restore from a suitable backup.

---

## 13. Best Practices

- Enable Recycle Bin proactively after proper change approval.
- Maintain regular Active Directory system-state backups.
- Test recovery procedures in a lab.
- Enable protection against accidental deletion where appropriate.
- Use least-privilege administrative accounts.
- Monitor domain controller replication.
- Document your recovery procedures.
- Review deleted-object retention settings.
- Restore parent containers before dependent child objects.
- Verify group memberships and permissions after recovery.
- Never use Recycle Bin as a replacement for backups.

---

## 14. Official References

- [Microsoft Learn - Enable and use Active Directory Recycle Bin](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/active-directory-recycle-bin)
- [Enable-ADOptionalFeature](https://learn.microsoft.com/en-us/powershell/module/activedirectory/enable-adoptionalfeature)
- [Get-ADOptionalFeature](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adoptionalfeature)
- [Get-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject)
- [Restore-ADObject](https://learn.microsoft.com/en-us/powershell/module/activedirectory/restore-adobject)

---

<div align="center">

### Learn. Practice. Implement.

**Created by Nisar Muhammad**

IT Tricks in 30 Seconds

[Instagram](https://www.instagram.com/nisarmohammed/) |
[GitHub](https://github.com/nisarnis-prog) |
[Portfolio](https://nisarmuhammad.netlify.app/)

If this guide helped you, consider starring the repository.

</div>
