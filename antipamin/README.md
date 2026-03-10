# antipamin 📱
### *Your Honestly Brutal Screen Time Coach*
> "Put it down. We're serious."

---

## What is this?

antipamin is an iOS app that uses sarcasm, a judgmental blob mascot named Norm, and occupation-specific shame to help people use their phones less. It is the only app honest enough to tell you to stop using apps — including this one.

---

## Project Setup

### Requirements
- **Xcode 15+**
- **iOS 17+** deployment target
- **Swift 5.9+**
- Apple Developer account (for device testing and FamilyControls)

### Steps to Build

1. **Open Xcode** → New Project → App
   - Product Name: `antipamin`
   - Bundle ID: `com.yourcompany.phoneshame`
   - Interface: SwiftUI
   - Language: Swift
   - Storage: None (we'll add SwiftData manually)
   - Minimum Deployment: iOS 17.0

2. **Add all source files** from the `antipamin/` directory to the project:
   - Drag the entire folder structure into the Xcode project navigator
   - Make sure "Copy items if needed" is checked
   - Add to the `antipamin` target

3. **Add the String Catalog**:
   - Add `Resources/Localizable.xcstrings` to the project
   - In project settings → Info → Localizations, add: English, German, Spanish, Turkish, Russian

4. **Set Info.plist values** from `Resources/Info.plist`:
   - Add `NSFamilyControlsUsageDescription` to your target's Info tab
   - Add `NSUserNotificationsUsageDescription`

5. **Add Capabilities** in Signing & Capabilities:
   - ✅ Push Notifications (for UNUserNotificationCenter)
   - ⏳ Family Controls *(request separately — see below)*

6. **Framework Linking** (all are system frameworks, no SPM needed):
   - SwiftUI — automatic
   - SwiftData — automatic  
   - Charts — automatic
   - UserNotifications — automatic
   - FamilyControls — add when entitlement approved

---

## Screen Time / FamilyControls Setup

antipamin uses Apple's Screen Time API (`FamilyControls` + `DeviceActivity`) to read usage data.

### Getting the Entitlement

1. Visit: https://developer.apple.com/contact/request/family-controls-distribution
2. Submit a request explaining your use case (screen time reduction app)
3. Once approved (usually 1-2 weeks), the entitlement is added to your App ID
4. In Xcode: Target → Signing & Capabilities → + Capability → **Family Controls**
5. Uncomment the entitlement in `antipamin.entitlements`
6. Update `ScreenTimeService.swift` — replace the mock authorization with real `AuthorizationCenter.shared.requestAuthorization()`

### Without the Entitlement (Development Mode)

The app works fully with **mock/simulated data**. `ScreenTimeService.generateMockData()` produces realistic usage patterns. All UI, charts, notifications, and onboarding work identically.

---

## Architecture

```
antipamin/
├── App/
│   ├── antipaminApp.swift         — @main entry, ModelContainer setup
│   ├── AppState.swift              — @Observable central state, in-app timer
│   └── ContentView.swift           — Phase switcher (onboarding / profile / main)
│
├── Models/
│   ├── UserProfile.swift           — SwiftData model + all enums (Gender, Occupation, etc.)
│   └── DailyUsageRecord.swift      — Usage records, Achievements, Notification logs
│
├── Services/
│   ├── NotificationService.swift   — UNUserNotificationCenter, full content pools
│   └── ScreenTimeService.swift     — FamilyControls wrapper + mock data generator
│
├── Views/
│   ├── Onboarding/                 — 4-screen onboarding flow
│   ├── ProfileCreation/            — 10 profile steps + 8 psych questions + archetype result
│   ├── Main/
│   │   ├── Home/                   — Dashboard (4 cards, Norm watching)
│   │   ├── Stats/                  — 6 Swift Charts visualizations
│   │   ├── Profile/                — Profile, Achievements, Notification Settings
│   │   ├── NotificationsLogView    — Shame log
│   │   ├── RewardView              — The anti-reward sequence
│   │   └── FiveMinuteWarningView   — 5-min in-app usage rule
│   └── Shared/
│       ├── NormView.swift          — Mascot (custom Canvas/Shape, no deps)
│       ├── AppColors.swift         — Color palette
│       ├── AppFonts.swift          — Typography + modifiers
│       └── CommonComponents.swift  — Reusable UI components
│
└── Resources/
    ├── Localizable.xcstrings       — 5 languages, culturally adapted sarcasm
    ├── Info.plist
    └── antipamin.entitlements
```

---

## Key Design Decisions

### No Third-Party Dependencies
Zero external SDKs. No analytics, no crash reporting, no Lottie, no nothing. Norm is built entirely from SwiftUI Canvas/Shape primitives.

### Privacy-First
- SwiftData, local only. Zero network calls.
- `DeviceActivity` framework never transmits data outside the device (Apple's own guarantee).
- Export and delete available from Settings at any time.

### The Sarcasm Engine
All copy exists in `Localizable.xcstrings`. Translations are **culturally adapted**, not mechanically translated:
- 🇩🇪 German: dry, bureaucratic humor
- 🇪🇸 Spanish: warmer but still pointed
- 🇹🇷 Turkish: idiomatically appropriate
- 🇷🇺 Russian: matter-of-fact bluntness

### Notification System
- Notifications are seeded from pools per user occupation
- Time scheduling respects quiet hours
- All three "intensity" settings are deliberately identical (by spec)
- The 5-minute in-app rule triggers escalating modals

### Norm (The Mascot)
- Drawn entirely in SwiftUI using `Shape`, `Path`, `Canvas`
- 9 moods, each with spring physics animations
- Eyes have bloodshot veins (always tired)
- Never smiles. He knows things.

---

## Notification Permissions

The sarcastic permission request reads:
> "We need permission to bother you. Ironic, we know."

This is set in `Info.plist` under `NSUserNotificationsUsageDescription`.

---

## IAP (Supporter Purchase)

One-time optional purchase at ~$2.99.

What it unlocks: A thank-you screen where Norm briefly, awkwardly looks up from his phone and gives a thumbs up. Then goes back to scrolling.

**To implement StoreKit 2:**
1. Add product `com.yourcompany.phoneshame.supporter` in App Store Connect
2. In `SupporterIAPView`, replace `triggerSupporterPurchase()` with a StoreKit 2 purchase flow
3. Set `profile.isSupporterIAP = true` on successful transaction

---

## App Store Metadata

| Field | Value |
|-------|-------|
| Name | antipamin |
| Subtitle | Put it down. We're serious. |
| Category | Health & Fitness |
| Secondary Category | Productivity |
| Age Rating | 12+ (Infrequent/Mild Profanity) |
| Price | Free |

**Description opener:**
> antipamin is the only app honest enough to tell you to stop using apps. Including this one. Especially this one.

**Keywords:** screen time, phone addiction, digital wellbeing, focus, mindfulness, notification, reduce usage

---

## Design Rules (Non-Negotiable)

1. Norm reacts to **every** major user action. Never static.
2. Every empty state, error, and loading screen has a sarcastic message.
3. No dark patterns. No fake urgency. No engagement loops.
4. The app must be usable in **under 30 seconds** per session.
5. Humor punches at the **behavior**, not the person. Never at mental health, body image, or genuine hardship.
6. The one-button goal screen must land as funny, not confusing.
7. The anti-reward sequence timing must feel earned.

---

## Contributing

There's nothing to contribute to. The app is an intervention. You should put your phone down and go work on something meaningful.

But if you find a bug, a PR is fine.

---

*antipamin was made by people who are also on their phones too much. It doesn't help that this is now their job.*
