# GTA-COMPANION

Native iPhone companion for Grand Theft Auto VI.

## Current foundation

- SwiftUI interface with a dark Leonida-inspired visual system
- Seven app areas: Start, Map / locations, Checklist, Guides, Collections, GTA Fits, Progress
- Local checklist powered by SwiftData
- Add, edit, complete, search, filter, and remove personal checklist entries
- Local editable records for map locations, guide notes, and collection items
- GTA Fits supports local outfit photos, edit, delete, duplicate, favorites, search, and sorting
- Outfit photos are resized and JPEG-compressed before being stored locally
- Mark entries complete, search, and filter by status/category origin
- Progress totals update from locally saved entries
- No analytics, advertising, paid APIs, or network dependency for personal checklist data

## Data integrity

The app does not invent missions, map coordinates, unlock requirements, or collectible locations. Map, guide, and collection modules are personal offline notebooks until verified game data with source references and spoiler/chapter metadata is added.

Personal checklist entries are clearly distinguished from verified guide content.

## Build

The GitHub Actions workflow uses a macOS runner, XcodeGen, and Xcode to build the iOS app and package an **unsigned IPA** artifact. Run it from Actions → iOS Build → Run workflow when a push made through an integration does not start a run.

An unsigned IPA is not directly installable on an iPhone. A valid signing certificate and provisioning profile (or a trusted signing service) are required for installation on a physical device.

## Privacy

This repository is public. Do not commit certificates, provisioning profiles, access tokens, passwords, or personal data.

## GTA Fits

- Native SwiftUI module with a local outfit creator and persistent wardrobe (SwiftData)
- Outfit fields for character, style, top, bottom, shoes, accessories, hairstyle, and notes
- Local drafts remain available offline
- Fully local and offline: no accounts, servers, subscriptions, or network calls
- Outfit photos and data are stored on the iPhone using PhotosPicker and SwiftData
- Discover, create, search, edit, and delete personal outfit concepts
- Concept labels in the creator are not claims about confirmed in-game clothing items
