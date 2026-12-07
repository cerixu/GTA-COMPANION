# GTA-COMPANION

Native iPhone companion for Grand Theft Auto VI.

## Current foundation

- SwiftUI interface with a dark Leonida-inspired visual system
- Six app areas: Start, Map, Checklist, Guides, Collections, Progress
- Local checklist powered by SwiftData
- Add and remove personal checklist entries
- Mark entries complete, search, and filter by status/category origin
- Progress totals update from locally saved entries
- No analytics, advertising, paid APIs, or network dependency for personal checklist data

## Data integrity

The gameplay reference database is deliberately not seeded with guessed missions, map coordinates, unlock requirements, or collectible locations. Verified game information will be added with source references and spoiler/chapter metadata.

Personal checklist entries are clearly distinguished from verified guide content.

## Build

The GitHub Actions workflow uses a macOS runner, XcodeGen, and Xcode to build the iOS app and package an **unsigned IPA** artifact.

An unsigned IPA is not directly installable on an iPhone. A valid signing certificate and provisioning profile (or a trusted signing service) are required for installation on a physical device.

## Privacy

This repository is public. Do not commit certificates, provisioning profiles, access tokens, passwords, or personal data.

## GTA Fits

- Native SwiftUI module with a local outfit creator and persistent wardrobe (SwiftData)
- Outfit fields for character, style, top, bottom, shoes, accessories, hairstyle, and notes
- Local drafts remain available offline
- Supabase community schema is provided in `Backend/supabase-gta-fits.sql`
- The community feed is intentionally marked as not connected until a Supabase project, URL, public anon key, authentication flow, and image storage integration are configured
- Concept labels in the creator are not claims about confirmed in-game clothing items
