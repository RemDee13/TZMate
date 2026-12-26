<p align="center"><img src="docs/assets/cover.webp" width="100%" alt="TZ Mate: know what time it is there before you call. One day from midnight to midnight with Los Angeles at 01:57, London at 09:57, Dubai at 13:57, Bangkok at 16:57 and Tokyo at 18:57, and the app window with contacts and their local time"></p>

<p align="center"><a href="https://github.com/RemDee13/TZMate/releases"><img src="docs/assets/download.png" width="50%" alt="Download TZ Mate for macOS 13 or newer, alpha"></a><a href="https://buymeacoffee.com/remdee13"><img src="docs/assets/coffee.png" width="50%" alt="Buy me a coffee"></a></p>

<h1 align="center">TZ Mate</h1>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-13%2B-1a1c5a?logo=apple&logoColor=white" alt="macOS 13 or newer">
  <img src="https://img.shields.io/badge/SwiftUI-native-4a48b0?logo=swift&logoColor=white" alt="Native SwiftUI app">
  <img src="https://img.shields.io/badge/WidgetKit-widget-4a48b0" alt="WidgetKit widget">
  <a href="https://github.com/RemDee13/TZMate/releases"><img src="https://img.shields.io/github/v/release/RemDee13/TZMate?include_prereleases&label=release&color=e58a6e" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-e58a6e" alt="License: MIT"></a>
</p>

<p align="center"><b>A menu bar app and a widget that show your client's local time before you call.</b></p>

<p align="center">
  <a href="#see-it">See it</a> ·
  <a href="#install">Install</a> ·
  <a href="#using-tz-mate">Using it</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#development">Development</a>
</p>

With clients in several countries it is easy to call too early, write too late, or book a meeting on the wrong side of midnight. TZ Mate answers in one click, without a calendar, a CRM or a browser tab. It is made for real estate agents, sales teams, recruiters, consultants, freelancers, support and remote workers.

## See it

<table>
  <tr>
    <td width="50%" align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/01-contacts-dark.png"><img src="docs/screenshots/01-contacts.png" width="100%" alt="Contacts tab: five clients with their city, local time, time difference and a label such as Good time, Evening or Late night"></picture></td>
    <td width="50%" align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/02-lookup-dark.png"><img src="docs/screenshots/02-lookup.png" width="100%" alt="Lookup tab: the phone code +7 lists Kazakhstan and Russia with the time in their time zones"></picture></td>
  </tr>
  <tr>
    <td valign="top"><b>Contacts.</b> Local time, the difference with yours, and whether it is a good time to call. A star puts the contact in the widget.</td>
    <td valign="top"><b>Lookup.</b> Type a phone code or a country. A shared code such as <code>+7</code> lists every country and time zone behind it.</td>
  </tr>
  <tr>
    <td width="50%" align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/03-converter-dark.png"><img src="docs/screenshots/03-converter.png" width="100%" alt="Convert tab: a time in one city and the same moment in another"></picture></td>
    <td width="50%" align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/04-settings-dark.png"><img src="docs/screenshots/04-settings.png" width="100%" alt="Settings tab: theme, 12 or 24-hour time, default time zone, launch at login"></picture></td>
  </tr>
  <tr>
    <td valign="top"><b>Convert.</b> Both sides are editable: "10:00 for the client, what is it for me?" and the other way round.</td>
    <td valign="top"><b>Settings.</b> Light, dark or system theme, 12 or 24-hour time, your own time zone, launch at login.</td>
  </tr>
</table>

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/05-widget-dark.png"><img src="docs/screenshots/05-widget.png" width="338" alt="TZ Mate widget with three favorite contacts and their local time"></picture></p>

<p align="center"><b>Widget.</b> Favorites at a glance. With no favorites it shows the first saved contacts.</p>

<p align="center"><sub>Screenshots of the real app with sample contacts.</sub></p>

## Install

> [!NOTE]
> The first public build is an alpha. It comes from GitHub Releases, not from the Mac App Store.

1. Open [Releases](https://github.com/RemDee13/TZMate/releases) and download the latest `.dmg`.
2. Open it and drag **TZ Mate** to **Applications**.
3. Launch TZ Mate. It appears in the menu bar.

<details>
<summary><b>macOS says it cannot check the app</b></summary>

Alpha builds may not be signed with a Developer ID and notarized yet, so Gatekeeper may warn you.

- macOS 13 and 14: right-click the app and choose **Open**.
- macOS 15 and newer: try to open the app, then go to System Settings → Privacy & Security and press **Open Anyway**.

</details>

<details>
<summary><b>Build it from source</b></summary>

You need macOS 13 or newer and Xcode.

1. Clone the repository and open `TZMate.xcodeproj`.
2. Select your Development Team for both targets, `TZMate` and `TZMateWidgetExtension`.
3. Enable App Groups for both targets: `group.com.remdee.tzmate`.
4. Build and run the `TZMate` scheme.

</details>

## Using TZ Mate

**Add a contact** with a country, a city and a time zone. Large countries offer each of their zones.

**Search in Lookup** by phone code or by country name:

| You type | You get |
| --- | --- |
| `+49` | Germany |
| `+7` | Kazakhstan and Russia |
| `+1` | Every country that shares the code, the United States and Canada among them |
| `Japan` | Japan |

**Add the widget** from the macOS widget gallery.

<details>
<summary><b>The widget does not appear in a local build</b></summary>

1. Build and run the main app.
2. Check that both targets use the same Development Team and App Group.
3. Open Settings → Widget Diagnostics.
4. Click **Repair Widget Storage**, then **Reload Widget**.
5. Remove the old widget and add a fresh **TZ Mate** widget.

</details>

## Privacy

No account, no backend, no analytics, no tracking. Contacts and settings stay on your Mac, the widget reads local App Group storage only, and everything works offline. More in [PRIVACY.md](PRIVACY.md).

TZ Mate has [Sparkle 2](https://sparkle-project.org) built in for updates, but no update feed is published yet, so new versions come from [Releases](https://github.com/RemDee13/TZMate/releases).

## Development

```sh
xcodebuild -scheme TZMate -configuration Debug build CODE_SIGNING_ALLOWED=NO
xcodebuild -scheme TZMateWidgetExtension -configuration Debug build CODE_SIGNING_ALLOWED=NO
scripts/build_release.sh   # ZIP and DMG in dist/
```

| Folder | What is there |
| --- | --- |
| `TZMate/` | The app: `App`, `Data`, `Models`, `Services`, `Utilities`, `Views` |
| `TZMateWidgetExtension/` | The widget |
| `docs/` | Pictures and release notes, with [the update setup](docs/releases/SPARKLE_UPDATES.md) |
| `scripts/` | The release build |

Before a public release go through [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) and [QA_CHECKLIST.md](QA_CHECKLIST.md).

## Roadmap

- DMG signed with a Developer ID and notarized
- Update feed
- Meeting time suggestions
- Contact import and export
- Homebrew cask
- Optional iCloud sync, later

## Contributing

Issues and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md). Please keep the app native, compact, local-first and focused on quick time zone decisions.

## Support the project

If TZ Mate saved you from a 2 a.m. call, a coffee keeps it moving.

<p align="center"><a href="https://github.com/RemDee13/TZMate/releases"><img src="docs/assets/download.png" width="50%" alt="Download TZ Mate for macOS 13 or newer, alpha"></a><a href="https://buymeacoffee.com/remdee13"><img src="docs/assets/coffee.png" width="50%" alt="Buy me a coffee"></a></p>

## License

[MIT](LICENSE). Made by [Anton Pavlov](https://github.com/RemDee13).
