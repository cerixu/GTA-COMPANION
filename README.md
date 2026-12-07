# GTA-COMPANION

Native iPhone companion for Grand Theft Auto VI.

## App modules

- SwiftUI interface with a dark Leonida-inspired visual system
- Seven app areas: Start, Map, Checklist, Guides, Collections, GTA Fits, Progress
- Embedded interactive Leonida map provided by GTA Town in an in-app WKWebView
- Local checklist powered by SwiftData
- Add, edit, complete, search, filter, and remove personal checklist entries
- Local editable records for guide notes and collection items
- GTA Fits supports local outfit photos, edit, delete, duplicate, favorites, search, and sorting
- Outfit photos are resized and JPEG-compressed before being stored locally
- Progress totals update from locally saved entries

## Internet and offline behavior

The app is allowed to use the internet. The interactive map and its online map data require a network connection and are loaded from GTA Town (https://gtatown.com/map) inside the app.

Personal checklist entries, guide notes, collection records, and GTA Fits data remain stored locally with SwiftData. Outfit photos are stored on the iPhone. Those personal records remain available offline; online map tiles, markers, and live map features may not.

The app does not currently download or bundle a complete copy of the third-party map for offline use.

## Data integrity and third-party content

The app embeds the third-party map rather than copying its map database or claiming its locations as our own. Map availability, features, content, and terms are controlled by the map provider. The app does not invent missions, map coordinates, unlock requirements, or collectible locations.

Personal checklist entries are distinguished from verified guide content.

## Build

The GitHub Actions workflow uses a macOS runner, XcodeGen, and Xcode to build the iOS app and package an unsigned IPA artifact. Run it from Actions → iOS Build → Run workflow when a push made through an integration does not start a run.

An unsigned IPA is not directly installable on an iPhone. A valid signing certificate and provisioning profile (or a trusted signing service) are required for installation on a physical device.

## Privacy

The app does not require an account for its local features. The embedded third-party map makes network requests to its provider when opened. Do not commit certificates, provisioning profiles, access tokens, passwords, or personal data.

## GTA Fits

- Native SwiftUI module with a local outfit creator and persistent wardrobe (SwiftData)
- Outfit fields for character, style, top, bottom, shoes, accessories, hairstyle, and notes
- Local drafts remain available offline
- Outfit photos and data are stored on the iPhone using PhotosPicker and SwiftData
- Discover, create, search, edit, and delete personal outfit concepts
- Concept labels in the creator are not claims about confirmed in-game clothing items
