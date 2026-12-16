# Windows Display Language and Keyboard Management Using PowerShell and Group Policy

Prepared by Nisar Muhammad

Restore US English after Windows opens in Arabic, keep existing Arabic or UK keyboards, and pilot the two computer policies shown in the IT Administrator Tricks reel. The 10-page illustrated guide walks through the current-user fix first, then sign-in settings and Group Policy.

- [Read the illustrated guide online](Windows-Display-Language-and-Keyboard-Management-Guide.pdf)
- [Download the PDF](https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP05-Windows-Display-Language/Windows-Display-Language-and-Keyboard-Management-Guide.pdf)

## Supporting scripts

| Script | Context | Purpose |
| --- | --- | --- |
| [Restore English display language](Scripts/Restore-EnglishDisplayLanguage.ps1) | Affected user | Sets the US English display override after confirmation that the display pack is installed. |
| [Set the default US keyboard](Scripts/Set-DefaultUSKeyboard.ps1) | Affected user or user logon | Preserves installed layouts and makes US the preferred input method. |
| [Set the sign-in US keyboard](Scripts/Set-SignInUSKeyboard.ps1) | Elevated administrator or SYSTEM startup | Optional legacy registry fallback with a backup and explicit opt-in. |
| [Test Windows language configuration](Scripts/Test-WindowsLanguageConfiguration.ps1) | Affected user, with elevation for some machine checks | Reports effective settings and optional GPResult output. |

## Start with a pilot

1. Read the relevant guide pages and confirm the English (United States) display pack on the pilot computer.
2. Review each script and your organization’s signing and execution requirements. Preview changes with `-WhatIf`.
3. Prefer the supported Windows 11 welcome-screen copy method where it fits. It also copies display language, regional format, and location. Read the rollback instructions before opting into the legacy registry method.
4. Verify on an actual test user session and sign-in screen before expanding the GPO scope.

The write scripts leave sign-out and restart to the operator. The example scripts have been syntax-checked. Windows device and domain deployment require local pilot validation.

[Instagram @nisarmohammed](https://www.instagram.com/nisarmohammed/) · [GitHub nisarnis-prog](https://github.com/nisarnis-prog)
