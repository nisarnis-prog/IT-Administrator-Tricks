<div align="center">

# Who Deleted My File?

## Windows Server File Auditing

![Level](https://img.shields.io/badge/Level-Beginner%20Friendly-16a34a)
![Platform](https://img.shields.io/badge/Platform-Windows%20Server-0078d4)
![Guide](https://img.shields.io/badge/Guide-Free%20PDF-orange)
![Pages](https://img.shields.io/badge/Pages-34-blue)

Identify deleted files, the user account used,
and the time of deletion using Windows Server
File Auditing and Event Viewer.

</div>

---

## Download the Free Guide

| Resource | Link |
|---|---|
| Read PDF Online | [Open Guide](Windows-Server-File-Auditing-Guide.pdf) |
| Download PDF | [Download Free PDF](https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP02-File-Server-Auditing/Windows-Server-File-Auditing-Guide.pdf) |

## What You Will Learn

- Enable Windows Server File System Auditing.
- Configure auditing on shared folders.
- Safely test file deletion.
- Open and filter Windows Security logs.
- Investigate Event IDs 4663 and 4660.
- Identify the deleted file and account used.
- Correlate security events.
- Investigate events using PowerShell.
- Troubleshoot common auditing issues.

## Quick Step-by-Step Overview

### Step 1 - Enable File System Auditing

Open Local Security Policy using `secpol.msc`.

Navigate to:

Advanced Audit Policy Configuration
> System Audit Policies
> Object Access
> Audit File System

Enable Success auditing.

For domain-managed servers, use an approved
Group Policy linked to the file server OU.

### Step 2 - Configure Folder Auditing

Right-click the shared folder and navigate to:

Properties > Security > Advanced > Auditing

Add the authorized test user or group.

Configure:

- Type: Success
- Applies to: This folder, subfolders and files
- Delete
- Delete subfolders and files

Verify that the test file inherits the auditing entry.

### Step 3 - Test File Deletion

Create a disposable file in an isolated test share.

Access the share from a client computer using
the test account and delete the test file.

Never delete production files for testing.

### Step 4 - Open Event Viewer

On the file server, open `eventvwr.msc`.

Navigate to:

Windows Logs > Security

Select Filter Current Log.

### Step 5 - Filter Security Events

Enter these Event IDs:

`4663,4660`

| Event ID | Description |
|---|---|
| 4663 | Audited object access |
| 4660 | Object deletion |
| 4656 | Handle requested |
| 5145 | Detailed share access check, if enabled |

### Step 6 - Investigate the Deletion

Inspect Event 4663 for:

- Object Name
- Account Name
- Account Domain
- Logon ID
- Handle ID
- Process ID
- DELETE access

Correlate with Event 4660 using the matching
server, account, handle, process, logon context
and closely related timestamps.

Event 4660 confirms deletion but does not
contain the filename.

Event 4663 alone does not prove completed
file deletion.

## Important Notes

- Auditing must be configured before deletion.
- Relevant security logs must still be available.
- Audit policy and folder auditing are both required.
- Auditing identifies the account used, not
  necessarily the physical person responsible.
- Auditing does not recover deleted files.
- Use backups or Previous Versions for recovery
  when available.

## Who Is This Guide For?

- IT beginners
- IT support engineers
- System administrators
- Windows Server administrators
- IT students

## Microsoft References

- [Audit File System](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/audit-file-system)
- [Event ID 4663](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/event-4663)
- [Event ID 4660](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/event-4660)

## Author

**Nisar Muhammad**

[Instagram](https://www.instagram.com/nisarmohammed/) |
[Portfolio](https://nisarmuhammad.netlify.app/) |
[GitHub](https://github.com/nisarnis-prog)

If you find this guide useful, consider starring
the repository.

---

[Back to IT Administrator Tricks](../../README.md)

Educational guide. Use only on systems you
are authorized to administer.