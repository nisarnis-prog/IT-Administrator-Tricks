# Windows Sandbox Configuration & Security Guide

**Prepared by Nisar Muhammad**

[Read PDF Online](Windows-Sandbox-Configuration-and-Security-Guide.pdf) · [Download Free PDF](https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP08-Windows-Sandbox/Windows-Sandbox-Configuration-and-Security-Guide.pdf) · [Download Configuration Files](#download-configuration-files)

Windows Sandbox opens a disposable Windows desktop for short, practical tests. This guide walks through checking requirements, enabling the feature, testing a harmless installer and selecting a profile with the access your test needs.

## Download configuration files

| Profile | Networking | Host folders | Use |
| --- | --- | --- | --- |
| [Restricted-Sandbox.wsb][restricted] | Off | None | Reduced-exposure offline session. Disables vGPU and enables Protected Client where supported. Clipboard transfer is unavailable. |
| [ReadOnly-Testing.wsb][readonly] | Off | One read-only folder | Supply a known file from a dedicated host folder. |
| [Online-Testing.wsb][online] | On | None | Benign software that needs internet access. Reachable network resources may be exposed. |
| [Automated-Testing.wsb][auto] | Off | None | Open the guest Windows folder in built-in File Explorer at sign-in. No external script is needed. |

All four disable clipboard sharing, audio input, video input and printer redirection. The profiles use XML. Review each file in a plain-text editor before double-clicking it to start a session.

For **ReadOnly-Testing**, create `C:\Sandbox-Testing\Installers` on your own host first, or edit `HostFolder` to an existing dedicated folder. The guest sees it at `C:\Testing\Installers`. Read-only access still exposes the folder's contents to guest apps.

## Requirements and safe use

Use a supported Windows edition, enable hardware virtualization and enable Windows Sandbox in Windows Features. Microsoft lists Windows 11 or Windows 10 1903+ on AMD64, or Windows 11 22H2+ on Arm64. Windows Home is unsupported. See the [official prerequisites](https://learn.microsoft.com/en-us/windows/security/application-security/application-isolation/windows-sandbox/windows-sandbox-install).

Use trusted installers and test data. Keep credentials and sensitive folders out of the guest. Closing Sandbox discards guest-local data. Changes to a writable host mapping can persist. See [configuration options and defaults](https://learn.microsoft.com/en-us/windows/security/application-security/application-isolation/windows-sandbox/windows-sandbox-configure-using-wsb-file).

The four downloads passed static XML and settings checks. Test them on your supported Windows build before relying on them in a workflow.

[Nisar Muhammad on Instagram](https://www.instagram.com/nisarmohammed/)

[restricted]: https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP08-Windows-Sandbox/Configurations/Restricted-Sandbox.wsb
[readonly]: https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP08-Windows-Sandbox/Configurations/ReadOnly-Testing.wsb
[online]: https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP08-Windows-Sandbox/Configurations/Online-Testing.wsb
[auto]: https://raw.githubusercontent.com/nisarnis-prog/IT-Administrator-Tricks/main/Episodes/EP08-Windows-Sandbox/Configurations/Automated-Testing.wsb
