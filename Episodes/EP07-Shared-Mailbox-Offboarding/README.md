# Microsoft 365 Employee Offboarding
## Shared Mailbox Configuration

**Author:** Nisar Muhammad

## Download the Configuration Guide

- [Read PDF Online](Microsoft-365-Shared-Mailbox-Offboarding-Guide.pdf)
- [Download Free PDF](https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP07-Shared-Mailbox-Offboarding/Microsoft-365-Shared-Mailbox-Offboarding-Guide.pdf)


Part of the IT Administrator Tricks series.

## Overview

When an employee leaves an organization, IT administrators
may need to preserve business emails while releasing the
Microsoft 365 license for reuse.

Converting the existing user mailbox to a shared mailbox
can help achieve this when licensing requirements are met.

## What You Will Learn

- Block the departing employee's sign-in.
- Revoke active sessions.
- Convert a user mailbox to a shared mailbox.
- Configure mailbox delegation.
- Understand Full Access, Send As and Send on Behalf.
- Verify the 50 GB unlicensed mailbox limit.
- Check archive, hold and compliance licensing requirements.
- Safely remove and reassign the license.
- Access the shared mailbox through Outlook.

## Configuration Workflow

1. Secure the departing employee's account.
2. Convert the existing mailbox to a shared mailbox.
3. Verify successful mailbox conversion.
4. Assign authorized mailbox delegates.
5. Check mailbox size and licensing requirements.
6. Preserve required OneDrive and other business data.
7. Remove the license when eligible.
8. Reassign the available license if required.
9. Verify mailbox access and incoming email delivery.

## Important Precautions

> Do not delete the user account associated with the
> shared mailbox.

- Keep direct sign-in blocked.
- Verify conversion before removing the license.
- Check archive, retention and compliance requirements.
- Shared mailboxes without a license are limited to 50 GB.
- Delegated users require appropriate Exchange Online licenses.
- Full Access does not automatically grant sending permissions.
- License removal does not automatically reduce subscription billing.
- Shared mailbox conversion is not an independent backup.

## Official Microsoft Documentation

- [Convert a user mailbox to a shared mailbox](https://learn.microsoft.com/en-us/microsoft-365/admin/email/convert-user-mailbox-to-shared-mailbox)
- [About shared mailboxes](https://learn.microsoft.com/en-us/microsoft-365/admin/email/about-shared-mailboxes)
- [Remove a former employee](https://learn.microsoft.com/en-us/microsoft-365/admin/add-users/remove-former-employee)

## Follow for More IT Administrator Tricks

Instagram: [@nisarmohammed](https://www.instagram.com/nisarmohammed/)

---

[Back to IT Administrator Tricks](../../README.md)