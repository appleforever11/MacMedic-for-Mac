<p align="center">
  <img src="Docs/Brand/macmedic-icon.png" alt="MacMedic for Mac app icon" width="160" height="160">
</p>

# MacMedic for Mac

**Understand what is wrong with your Mac before changing anything.**

MacMedic for Mac is a native SwiftUI troubleshooting assistant for users and technicians. It is designed for calm, local-first diagnostics across storage, performance, permissions, Microsoft 365, network, battery, printers, and management checks.

MacMedic is not a Mac cleaner, optimizer, antivirus, or speed booster. It focuses on scan, explain, guide, and export workflows so users can make informed decisions without scareware copy or destructive automation.

## Screenshots

![MacMedic overview dashboard](Docs/Screenshots/01-overview.png)

![Interactive storage map](Docs/Screenshots/02-storage-map.png)

![Microsoft 365 troubleshooting center](Docs/Screenshots/03-microsoft-365.png)

![Permissions Doctor](Docs/Screenshots/04-permissions-doctor.png)

## What It Does

- Shows a dashboard with Mac model, macOS version, serial number when available, Apple Silicon or Intel details, memory, storage, uptime, reboot time, and network status.
- Scans common storage pressure points such as Downloads, Desktop, Trash, OneDrive folders, Outlook cache, Teams cache, iOS backups, Mail downloads, Adobe caches, and safe-to-read user caches.
- Provides a Microsoft 365 troubleshooting center for Outlook, OneDrive, Teams, and Office repair guidance.
- Guides users through macOS privacy permissions such as Full Disk Access, Accessibility, Screen Recording, Camera, Microphone, Input Monitoring, Files and Folders, Notifications, and Login Items.
- Summarizes network, performance, battery, printer, and MDM / management state.
- Exports local Markdown and text reports for technician handoff.
- Keeps destructive actions out of the default workflow.

## Build Variants

This project supports two macOS app variants:

- **MacMedicAppStore**: sandboxed App Store build with premium feature gating and no bundled third-party installers.
- **MacMedicPersonal**: personal/work build with full technician workflow enabled.

The public repository does not include generated `.app` bundles, local archives, PPPC profiles, App Store submission notes, or third-party installer packages.

## Requirements

- macOS 15 or later
- Xcode with Swift 6 support
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Generate The Xcode Project

```zsh
xcodegen generate
open MacMedic.xcodeproj
```

## Build Locally

App Store-style local build:

```zsh
./scripts/build-app-store-local.sh
```

Manual personal build:

```zsh
xcodegen generate
xcodebuild \
  -project MacMedic.xcodeproj \
  -scheme MacMedicPersonal \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  build
```

## Safety Positioning

MacMedic is built around troubleshooting-first behavior:

- No automatic file deletion.
- No fake health scores.
- No automatic Office reset in the App Store build.
- No process killing in the MVP workflow.
- No MDM profile modification.
- No report uploads.
- No analytics by default.
- No inspection of personal document contents, email contents, browser history, passwords, or tokens.

Reports may include device and app diagnostic metadata, but they are exported only when the user chooses a local destination.

## Repository Notes

The personal build can support Office Reset-oriented workflows, but third-party installers are intentionally excluded from this public source tree unless redistribution rights are confirmed. App Store builds should remain guidance-only for third-party reset tools.

## License

No open-source license has been selected yet. All rights reserved unless a license is added later.
