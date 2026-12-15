# GTA-COMPANION

Native iPhone companion for Grand Theft Auto VI.

## App modules

- SwiftUI interface with a dark Leonida-inspired visual system
- Eight app areas: Start, Map, Checklist, Kronika, Database, Collections, GTA Fits, Progress
- Searchable GTA VI database with sourced entries for characters, locations, vehicles, weapons, style, and businesses
- Chapter-by-chapter Leonida Chronicle with points of no return, missables, optional rewards, recommended activities, source links, and local completion tracking
- Source links and clear availability labels, including Ultimate Edition content
- Local item tracking in the database, stored through SwiftData
- Personal offline guide notes remain available from the Database section
- Full Polish GTA Town interactive map in WKWebView, using its 3D map, search, map layers, filters, route planner, saved places, and found-item tracking
- Embedded GTA Fits community catalogue in an in-app WKWebView
- Local checklist powered by SwiftData
- Add, edit, complete, search, filter, and remove personal checklist entries
- Local editable records for guide notes and collection items
- GTA Fits supports local outfit photos, edit, delete, duplicate, favorites, search, and sorting
- Outfit photos are resized and JPEG-compressed before being stored locally

## GTA VI database and verification

The first in-app catalogue contains a starter set of entries grounded in Rockstar Games and PlayStation materials. It is intentionally not presented as a complete 100% game database. Each entry links to its source, and edition-specific content is labelled separately. The catalogue can be expanded as more in-game discoveries are verified.

## Internet and offline behavior

The app is allowed to use the internet. The full interactive map and its online map data require a network connection and are loaded from GTA Town's Polish map (https://gtatown.com/pl/map) inside the app. WKWebView uses its persistent website data store so the map provider's on-device progress can remain available between launches. Cross-device sync is optional and handled by GTA Town. The community outfit catalogue is loaded from GTA Fits (https://gtafits.com) inside the app.

Personal checklist entries, guide notes, collection records, and locally created GTA Fits outfits remain stored locally with SwiftData. Outfit photos are stored on the iPhone. Those personal records remain available offline; online map tiles, markers, and live website content may not.

The app does not currently download or bundle a complete copy of either third-party website for offline use. Both embedded websites display loading and retry states when a page cannot be reached.

## Data integrity and third-party content

The app embeds third-party websites rather than copying their map databases, outfit catalogues, images, or claiming their content as our own. GTA Town and GTA Fits are community resources, not official Rockstar services. GTA Town's map pins use community datasets, map-view captures, reference data, and some in-game footage; its methodology notes that not every pin has been independently verified in-game. Check the source/methodology on a location page when exact placement matters. Their availability, features, content, and terms are controlled by their respective providers.

The chapter Chronicle is an independently authored guide built from public walkthrough research. Mission cut-offs and optional rewards are linked to their sources. When guides disagree or a cosmetic detail comes from a single community guide, the entry is labelled with that uncertainty instead of being presented as a guaranteed fact.

Personal checklist entries are distinguished from verified guide content. Outfit creator labels are concepts and are not claims about confirmed in-game clothing items.

## Build

The GitHub Actions workflow uses a macOS runner, XcodeGen, and Xcode to build the iOS app and package an unsigned IPA artifact. Run it from Actions → iOS Build → Run workflow when a push made through an integration does not start a run.

An unsigned IPA is not directly installable on an iPhone. A valid signing certificate and provisioning profile (or a trusted signing service) are required for installation on a physical device.

## Privacy

The app does not require an account for its local features. The embedded third-party websites make network requests to their providers when opened. Do not commit certificates, provisioning profiles, access tokens, passwords, or personal data.
