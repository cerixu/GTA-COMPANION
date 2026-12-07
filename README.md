# GTA-COMPANION

Native iOS companion app for Grand Theft Auto VI.

## Project principles

- Native SwiftUI interface, designed for iPhone
- Offline-first progress tracking with SwiftData
- No paid APIs, analytics SDKs, or advertising
- Game facts, map coordinates, unlock conditions, and completion criteria must be verified before being shipped
- Unverified gameplay information is never presented as fact

## Build

The Xcode project is generated from `project.yml` using XcodeGen on a macOS GitHub Actions runner.

The workflow builds an unsigned iOS app and packages it as an unsigned IPA artifact. **An unsigned IPA is not directly installable**: installation on a physical iPhone requires signing with a valid certificate and provisioning profile (or a trusted signing service).

## Repository visibility

This repository is public. Never commit signing certificates, provisioning profiles, API keys, passwords, or personal data.

## Current status

Initial native app foundation. Gameplay database and map content are intentionally empty until their facts and locations can be verified.
