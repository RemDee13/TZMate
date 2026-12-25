# TZ Mate

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-111827?style=for-the-badge&logo=apple)
![Swift](https://img.shields.io/badge/Swift-5-orange?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-native-0F766E?style=for-the-badge)
![WidgetKit](https://img.shields.io/badge/WidgetKit-widget-2563EB?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-black?style=for-the-badge)
[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/remdee13)

**TZ Mate** is a native macOS menu bar app and widget for checking client local time, converting time zones, and planning international calls.

Before you call or message an international client, check their local time in one click.

![TZ Mate preview](docs/assets/readme-hero.svg)

## Why TZ Mate Exists

If you work with international clients, it is easy to call too early, message too late, or schedule a meeting across the wrong day boundary. TZ Mate is a small local-first utility for people who need fast timezone confidence without opening a calendar, CRM, or browser tab.

Built for real estate agents, sales teams, recruiters, consultants, freelancers, support teams, and remote workers.

## Features

- Native macOS menu bar app
- Compact SwiftUI popover
- Contacts with each client's local time
- Favorite contacts and macOS WidgetKit widget
- Phone code lookup, including shared codes like `+1` and `+7`
- Country name lookup
- Bidirectional time converter
- Multiple time zones for large countries
- Time status labels: early morning, good time, evening, late night
- Light, dark, and system theme
- 12-hour and 24-hour time format
- Launch at Login
- Quit action from Settings and the status item menu
- Sparkle update-checking foundation for future GitHub Releases
- Local-first storage
- Works offline

## Install

The first public build is an **alpha/developer preview**. It is distributed through GitHub Releases, not the Mac App Store.

![Install TZ Mate](docs/assets/install-flow.svg)

### Option 1: Download From GitHub Releases

1. Open [GitHub Releases](https://github.com/RemDee13/TZMate/releases).
2. Download the latest `TZMate-... .dmg`.
3. Open the DMG.
4. Drag **TZ Mate** to **Applications**.
5. Launch **TZ Mate** from Applications. The app appears in the macOS menu bar.

Alpha builds may show a macOS Gatekeeper warning if they are not Developer ID signed and notarized yet. For testing, you may need to right-click the app and choose **Open**. A polished public binary release should be Developer ID signed and notarized.

### Option 2: Build From Source

Requirements:

- macOS 13 Ventura or newer
- Xcode with macOS development tools

Steps:

1. Clone the repository.
2. Open `TZMate.xcodeproj` in Xcode.
3. Select your Development Team for both targets:
   - `TZMate`
   - `TZMateWidgetExtension`
4. Enable App Groups for both targets:

```text
group.com.remdee.tzmate
```

5. Build and run the `TZMate` scheme.

Unsigned verification builds:

```sh
xcodebuild -scheme TZMate -configuration Debug build CODE_SIGNING_ALLOWED=NO
xcodebuild -scheme TZMateWidgetExtension -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

## Using TZ Mate

### Contacts

Add clients or teammates with their country, city, and IANA time zone. TZ Mate shows their current local time, time difference, and whether it is a good time to call.

### Lookup

Search by phone code or country name:

- `+49` -> Germany
- `+1 212` -> United States and Canada
- `+7` -> Russia and Kazakhstan
- `Japan` -> Japan
- `United Kingdom` -> UK time zones

### Convert

Use the Convert tab to plan calls across time zones. Both sides are editable, so you can answer:

- If it is 10:00 for the client, what time is it for me?
- If it is 16:00 for me, what time is it for the client?

### Widget

Add the TZ Mate widget from the macOS widget gallery to see favorite contacts at a glance. Favorites appear first; if there are no favorites, the widget shows the first saved contacts.

If the widget does not appear during local development:

1. Build and run the main app.
2. Confirm both targets use the same Development Team and App Group.
3. Open Settings -> Widget Diagnostics.
4. Click **Repair Widget Storage**.
5. Click **Reload Widget**.
6. Remove the old widget and add a fresh **TZ Mate** widget.

## Screenshots

Real screenshots should be added before the first polished public binary release.

- Contacts tab: `docs/screenshots/01-contacts.png`
- Phone lookup: `docs/screenshots/02-add-contact-phone-lookup.png`
- Converter: `docs/screenshots/03-converter.png`
- Settings: `docs/screenshots/04-settings.png`
- Widget: `docs/screenshots/05-widget.png`

## Privacy

- No account required
- No backend
- No analytics
- No tracking
- Contacts and settings stay on your Mac
- The widget reads local App Group storage only
- Optional update checks use Sparkle and the configured HTTPS appcast URL

## Updates

TZ Mate includes Sparkle 2 as the update-checking foundation for GitHub Releases distribution.

Production automatic updates require:

- Developer ID signing
- Apple notarization
- Sparkle EdDSA public key in the app
- Sparkle-signed release archives
- HTTPS `appcast.xml`

The current appcast URL is:

```text
https://remdee13.github.io/TZMate/appcast.xml
```

## Development

List schemes:

```sh
xcodebuild -list
```

Build the app:

```sh
xcodebuild -scheme TZMate -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

Build the widget extension:

```sh
xcodebuild -scheme TZMateWidgetExtension -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

Create local release artifacts:

```sh
scripts/build_release.sh
```

The script creates a ZIP and DMG under `dist/`. Public binary releases should be signed with Developer ID and notarized before broad distribution.

## Project Structure

```text
TZMate/
├── TZMate.xcodeproj
├── TZMate/
│   ├── App/
│   ├── Data/
│   ├── Models/
│   ├── Services/
│   ├── Utilities/
│   ├── Views/
│   ├── Assets.xcassets/
│   ├── Info.plist
│   └── TZMate.entitlements
├── TZMateWidgetExtension/
├── docs/
│   ├── assets/
│   ├── releases/
│   └── screenshots/
├── scripts/
├── README.md
├── LICENSE
├── CONTRIBUTING.md
├── PRIVACY.md
├── CHANGELOG.md
├── QA_CHECKLIST.md
└── RELEASE_CHECKLIST.md
```

## Distribution

Initial distribution is through GitHub Releases. The Mac App Store is not planned for the initial version.

Recommended public release path:

1. Build Release archive.
2. Sign with Developer ID.
3. Notarize with Apple.
4. Package as DMG.
5. Upload to GitHub Releases.
6. Publish Sparkle appcast when updates are ready.

## Roadmap

- Developer ID signed and notarized DMG
- Real screenshot set
- Meeting time suggestions
- Contact import/export
- Homebrew cask
- Optional iCloud sync later

## Author

Anton Pavlov  
GitHub: https://github.com/RemDee13

## Contributing

Issues and pull requests are welcome. Please keep the app native, compact, local-first, and focused on quick time-zone decisions.

## License

MIT License. See [LICENSE](LICENSE).
