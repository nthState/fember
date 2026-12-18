# App Store submission

Everything for putting Fember 2.0 on the App Store, ready to paste into App Store Connect.

| | |
| --- | --- |
| Bundle ID | `com.fember.universal` |
| Apple ID (app) | `1087881862` |
| Team | `QA8E8RMHCT` |
| Version / build | `2.0` / `1` (set in the project's build settings) |
| Devices | iPhone and iPad (the app is universal) |

```
AppStore/
  README.md                    this checklist
  privacy-policy.md            a draft policy to publish
  metadata/en-GB/              one text file per App Store Connect field
  Screenshots/
    iPhone-6.9in-1320x2868/    six screenshots, in upload order
    iPad-13in-2064x2752/       the same six for iPad
    source/                    the generator for the screenshots
```

## Before you start

1. **Check the version.** This is an update to an existing listing, so `2.0` has to be higher than the version that's live. If it isn't, change `MARKETING_VERSION` in the `fember` target's build settings.
2. **Check what's already there.** Your listing already has a name, categories, pricing and review contact details. Compare them with the suggestions below and keep whatever you prefer.
3. **Archive and upload.** In Xcode choose *Product > Archive*, then *Distribute App > App Store Connect*. Each upload needs a new build number (`CURRENT_PROJECT_VERSION`). The export-compliance question is already answered in `Info.plist` (no encryption).

## What I couldn't fill in

These need you, so they're left out rather than guessed:

- **Support URL** (required) and, if you use one, the **Marketing URL**
- **Privacy Policy URL** (required): publish `privacy-policy.md` somewhere public, then paste the address
- **Copyright**, for example `2026 Your Name or Company`
- **App Review contact details** (name, phone, email), if they aren't already saved on the listing

## Version page (the 2.0 version)

| Field | Value | Limit |
| --- | --- | --- |
| Promotional Text | `metadata/en-GB/promotional_text.txt` | 126 / 170 |
| Description | `metadata/en-GB/description.txt` | 1371 / 4000 |
| Keywords | `metadata/en-GB/keywords.txt` | 100 / 100 |
| What's New in This Version | `metadata/en-GB/release_notes.txt` | 511 / 4000 |
| Screenshots | see below | |
| Build | choose the build once it has finished processing | |

## App Information

| Field | Suggestion |
| --- | --- |
| Name | `Fember: Number Memory` (21 / 30), or keep your current name |
| Subtitle | `How many digits can you hold?` (29 / 30) |
| Primary category | Education |
| Secondary category | Games (Puzzle) |
| Content Rights | No third-party content. The Space Grotesk typeface is licensed under the SIL Open Font License, which allows this. |

The listing text is written in British English. If the listing's primary language is English (U.S.), the only spellings that differ are "practise" and "practising".

## Age rating

Answer **None** to every content question (no violence, gambling, mature themes, web access, user-generated content and so on). That gives **4+**.

## App Privacy

**Data Not Collected.** This matches the code: Fember has no networking, no analytics, no advertising and no permissions. Settings and scores are stored locally on the device.

- Does the app use the advertising identifier? **No**
- Does the app track users? **No**

## App Review information

- **Sign-in required:** No
- **Notes:**

  > Fember is a memory game with no account, network access or in-app purchases. On first launch two introduction screens explain the game: tap Next, then Start playing. On the start screen tap Start. Digits are shown, then hidden, and the player types them back on the on-screen number pad. "How to play" on the start screen shows the introduction again.

## Screenshots

Upload the files in each folder in name order (`01` to `06`):

| Display | Folder | Size |
| --- | --- | --- |
| iPhone 6.9" | `Screenshots/iPhone-6.9in-1320x2868` | 1320 × 2868 |
| iPad 13" | `Screenshots/iPad-13in-2064x2752` | 2064 × 2752 |

App Store Connect scales the 6.9" set down for the smaller iPhone sizes, and the 13" set for smaller iPads.

**These are mock-ups, not captures from the running app.** They were drawn from the SwiftUI code (same colours, spacing, wording and typeface), but the system font is a stand-in for San Francisco and the native controls (the segmented pickers, stepper and slider) are approximations. Before you submit, either check them against the real app or replace them with real captures:

```bash
xcrun simctl io booted screenshot ~/Desktop/home.png
```

Use an iPhone 16 Pro Max (or other 6.9") simulator and an iPad Pro 13-inch simulator.

To regenerate the mock-ups after changing the app, edit `Screenshots/source/screens.html` and run:

```bash
cd AppStore/Screenshots/source
node render.js
```

That needs [Playwright](https://playwright.dev). The captions are in the `SCREENS` table in `screens.html`.

## Release

On the version page, choose how it goes live (manually, automatically, or on a date), then **Add for Review** and **Submit for Review**. Submitting is the one step in this list that can't easily be taken back, so do it last.
