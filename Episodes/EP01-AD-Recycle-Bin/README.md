![Active Directory Recycle Bin](Images/episode-header.svg)

[Back to all IT Administrator Tricks](../../README.md)

## What is Active Directory Recycle Bin?

Imagine you accidentally delete an employee's Active Directory account.

Instead of creating a new account and assigning all the permissions again, you can recover the original account using Active Directory Recycle Bin.

When recovered successfully, the account retains its original identity and group memberships.

> [!IMPORTANT]
> Recycle Bin must have been enabled before the account was deleted. Recovery is also limited to the configured deleted-object retention period.

## What you will learn

- Check whether Recycle Bin is enabled.
- Enable it using the Windows graphical interface.
- Recover a deleted user.
- Verify that the account and group memberships are restored.

**Difficulty:** Beginner  
**Requirements:** Active Directory environment and appropriate administrator access.

The images below are illustrated training examples. Actual Windows interface appearance may vary slightly.

---

# Part 1 - Check and Enable Recycle Bin

## Step 1 - Open Active Directory Administrative Center

1. Sign in to your domain controller or authorized management computer.
2. Open **Server Manager**.
3. Click **Tools**.
4. Select **Active Directory Administrative Center**.

![Open Active Directory Administrative Center](Images/01-open-adac.svg)

**Quick shortcut:** Press Windows + R, type `dsac.exe` and press Enter.

## Step 2 - Check the Recycle Bin status

1. Select your domain from the left panel.
2. Look at the **Tasks** panel on the right.
3. Find **Enable Recycle Bin**.

![Enable Recycle Bin](Images/02-enable-recycle-bin.svg)

If the option is available, Recycle Bin may not be enabled.

If it is greyed out, the feature may already be enabled. You can confirm this using the PowerShell command at the end of this guide.

## Step 3 - Enable Recycle Bin

If Recycle Bin is not enabled:

1. Confirm that your forest and domain functional levels are Windows Server 2008 R2 or later.
2. Ensure you have the required forest-level administrative authorization.
3. Verify that domain controller replication and backups are healthy.
4. Click **Enable Recycle Bin**.
5. Read the warning and click **OK**.
6. Acknowledge the refresh message.
7. Press **F5** to refresh the console.

![Confirm Recycle Bin activation](Images/03-confirm-enable.svg)

> [!CAUTION]
> Enabling Recycle Bin is a permanent forest-wide change. It cannot be disabled afterwards. Obtain approval before enabling it in production.

Once the change has replicated, you should see the **Deleted Objects** container in AD Administrative Center.

---

# Part 2 - Recover a Deleted User

If you already have a deleted user to recover, skip the optional lab exercise and go directly to Step 5.

## Step 4 - Optional: Create and delete a dummy user

If you want to practise safely, use an isolated Active Directory lab.

1. Open **Server Manager > Tools > Active Directory Users and Computers**.
2. Right-click your lab domain and select **New > Organizational Unit**.
3. Name the OU `RecycleBin-Lab`.
4. Right-click the new OU and select **New > User**.
5. Create a dummy account named `John Smith Test` with the username `recyclebin-test01`.
6. Set a suitable lab password and finish creating the account.
7. Optionally, add the account to a non-privileged lab security group using the **Member Of** tab.
8. Record the group membership before deletion.
9. Right-click the dummy account and select **Delete**.
10. Verify that it is the correct test account and confirm.

![Delete a test user](Images/04-delete-test-user.svg)

> [!WARNING]
> Never delete a real employee account simply to test this feature.

## Step 5 - Open Deleted Objects

1. Open **Active Directory Administrative Center** again.
2. Select the correct domain.
3. Open **Deleted Objects**.
4. Find the user account you want to recover.

Check the user's name and previous location before restoring it.

## Step 6 - Restore the account

1. Select the deleted user.
2. Look at the **Tasks** panel on the right.
3. Click **Restore**.

![Restore a deleted user](Images/05-restore-user.svg)

You have two recovery options:

| Option | What it does |
|---|---|
| **Restore** | Returns the user to its original location. |
| **Restore To...** | Lets you choose a different existing OU or container. |

Use Restore To if the original OU is no longer available, or restore the original parent OU first.

The user should disappear from the Deleted Objects list after successful restoration and refresh.

## Step 7 - Verify the restored user

1. Open **Active Directory Users and Computers**.
2. Navigate to the user's original OU.
3. Confirm that the user account has returned.
4. Right-click the user and select **Properties**.
5. Open the **Member Of** tab.
6. Verify the original group memberships.

![Verify restored group memberships](Images/06-verify-restored-user.svg)

Also verify that the account has the expected enabled or disabled status and that authorized access works correctly.

**Recovery complete!**

---

# Part 3 - Optional PowerShell Commands

You do not need PowerShell to complete the graphical recovery steps above.

These commands are useful if you want to check the configuration or learn more.

## Check whether Recycle Bin is enabled

Open PowerShell on a computer with the Active Directory module installed.

```powershell
Import-Module ActiveDirectory

Get-ADOptionalFeature -Identity "Recycle Bin Feature" |
    Select-Object Name, EnabledScopes
```

### Understand the result

| EnabledScopes | Meaning |
|---|---|
| Contains a configuration scope | Recycle Bin is enabled |
| Empty | Recycle Bin is not enabled |

This command only checks the status. It does not change anything.

## Check the deleted-object retention period

```powershell
$Config = (Get-ADRootDSE).configurationNamingContext

$DN = "CN=Directory Service,CN=Windows NT,CN=Services,$Config"

Get-ADObject -Identity $DN `
    -Properties tombstoneLifetime, msDS-DeletedObjectLifetime |
    Select-Object tombstoneLifetime, msDS-DeletedObjectLifetime
```

If `msDS-DeletedObjectLifetime` is empty, the effective tombstone lifetime is used.

For example, if the tombstone lifetime is 180 days and the deleted-object lifetime is empty, the recovery window is 180 days.

The actual retention period depends on your forest configuration.

---

# Frequently Asked Questions

### Can I recover a user deleted before Recycle Bin was enabled?

No. You must investigate supported backup and recovery options instead.

### Will the user's group memberships be restored?

Yes, existing directory group memberships are normally recovered when the object is successfully restored.

### Will the original SID be restored?

Yes. The original security identifier is preserved.

Existing resource permissions can work again if their original access control entries are still present.

### Can I recover deleted files using AD Recycle Bin?

No. It recovers Active Directory objects, not files or application data.

### Can I disable Recycle Bin after enabling it?

No. Enabling it is irreversible.

### Why can't I find the deleted user?

Possible reasons:

- Recycle Bin was not enabled before deletion.
- The recovery period has expired.
- You selected the wrong domain.
- Replication has not completed.
- You do not have sufficient permissions.

### Does Recycle Bin replace Active Directory backups?

No. Continue maintaining regular, verified Active Directory backups.

---

## Quick Reference

| Task | Where to go |
|---|---|
| Open AD Administrative Center | `dsac.exe` |
| Open AD Users and Computers | `dsa.msc` |
| Enable Recycle Bin | ADAC > Domain > Enable Recycle Bin |
| Recover a user | ADAC > Deleted Objects > Restore |
| Verify group membership | ADUC > User Properties > Member Of |

## Official Microsoft Documentation

[Enable and use Active Directory Recycle Bin](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/active-directory-recycle-bin)

---

<div align="center">

**IT Administrator Tricks - By Nisar Muhammad**

[Instagram](https://www.instagram.com/nisarmohammed/) |
[Back to all guides](../../README.md)

</div>
