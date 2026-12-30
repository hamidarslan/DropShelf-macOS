# Privacy and data handling

**DropShelf for macOS · Last reviewed: 30 December 2026 · Build 79**

DropShelf is designed as a local desktop utility. Its current source does not contain an analytics client, a DropShelf cloud account, or an automatic upload of users' files or clipboard history. Features that communicate with other services are identified below.

## What happens on your Mac

| Feature | Data and purpose | Retention and controls |
| --- | --- | --- |
| File shelf and history | Paths, file names, text or links you intentionally drop or add; generated previews and outputs where needed | Shelf/history state is local and in memory. Generated files may be retained in private temporary staging for restore; history clearing, eviction, startup and normal termination clean up unreferenced generated files. Exports remain where you save them. |
| Clipboard history | Optional supported text/URL representations from new clipboard copies | Off by default. In-memory history only, one-hour default expiry, user-adjustable; clearing, disabling, locking, sleep or quitting removes retained entries. Supported sensitive markers are skipped, but unmarked secrets may still be captured. |
| Preferences | Local appearance, settings, clipboard settings, integration and app-organization preferences | Stored via macOS preferences; can be changed through Settings. |
| Menu bar organizer | Read-only Accessibility checks of its own menu-bar controls when verification is enabled | Local checks and saved configuration; permission may be revoked in System Settings. |
| Optional Auto Quit | App identities, window lifecycle and state for the last-window rule | Off by default; window tracking stays in memory. Preferences and exception app identifiers remain local. |
| Image/PDF tools | Files you select for conversion, compression, OCR and editing | Processing is local. Generated files use staging; explicitly saved outputs are retained at their destination. |
| Optional background-removal model | Downloaded model files and compiled cache | Download begins only after an explicit model-install action. Stored locally; removable within model settings. |
| Local diagnostics | Operational status and error codes; optional drag diagnostic metadata | Local system logging is subject to macOS retention. Do not send logs without inspecting/redacting them. |

See the more detailed [clipboard privacy](docs/CLIPBOARD_PRIVACY.md) and [security policy](SECURITY.md) for limitations, retention details and protections.

The app runs outside App Sandbox and operates with the current user's filesystem privileges and the permissions allowed by macOS. Owner-only staging permissions and clearing do not constitute secure erasure or protection against a compromised Mac. Other apps, operating-system features, backup tools and sync services may process content outside DropShelf's control.

## Network and third-party services

- **Model installation:** the optional Quality model is fetched from pinned Hugging Face URLs. Only model downloads are intended; images submitted to background removal are processed on the Mac. The host may receive ordinary connection information such as IP addresses. See [Hugging Face's privacy policy](https://huggingface.co/privacy).
- **AirDrop and opening links:** when you choose these actions, macOS or the default browser handles communication. Recipient apps and services control what they receive. Copying, sharing, moving or exporting content can create additional copies outside the app.
- **Repository and downloads:** browsing GitHub, obtaining releases, submitting issues or reporting vulnerabilities involves GitHub. See [GitHub's privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement). Public issues and their attachments are public.
- **Support:** maintainers may read the information you voluntarily provide in issues and reports for troubleshooting. Submit minimal, redacted, synthetic examples. Do not upload sensitive clipboard contents, documents, access tokens or identifiable records.

## Your choices

You can leave clipboard history and Auto Quit disabled, revoke Accessibility permission, turn off optional integrations, remove the downloaded model, clear history and manage exported files separately. The main app does not need a DropShelf account.

For ordinary support use [SUPPORT.md](SUPPORT.md); use the private security-reporting route in [SECURITY.md](SECURITY.md) for security issues. For a privacy query, request a private contact route without putting personal information into a public issue.

This is a product data-handling disclosure. It does not certify GDPR compliance or determine the legal role of every user or organization. Before operating a paid or hosted service or collecting personal data centrally, the maintainer must assess applicable controller disclosures, legal basis, retention and rights procedures.
