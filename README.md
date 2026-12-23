# Ring Rotation

An iPhone app for a ringer who checks out customers for floor sellers. It keeps a fair rotation, so every seller gets an even share of the rings, and shows the employee number to enter for credit.

## What it does

**Ring tab** (used at the register)
- **Ringing now:** the current seller's name and employee number, large.
- **Rang for [name] ✓** credits them, moves them to the back of the line and plays a haptic.
- **Skip for now** swaps the current seller with the next available one, so they're first again after this ring.
- **On break** takes a seller out of the rotation. They keep their place and are skipped until they're back.
- **Up next:** the next three available sellers in order.
- **Sales by seller:** sales this shift, how many are on the floor and on break, then every seller in rotation order with a sales bar and a Break / Back button.
- Every action can be undone.

**Floor tab** (setting up the shift)
- Add sellers with their employee number. New sellers join the end of the rotation.
- Tap a seller to edit their name, number or sales count. Swipe to remove or put them on break.
- Tap **Edit** to drag sellers into order.
- Ring log of the last 30 rings and skips.
- **New shift: keep sellers** resets counts, breaks and the log. **Clear everyone** empties the list.

Data is saved on the phone as JSON in the app's Application Support folder, so it survives closing the app.

## Architecture (MVVM)

```
RingRotation/
├── App/
│   └── RingRotationApp.swift      Entry point; creates the shared store
├── Models/                        Plain value types, no UI, fully unit tested
│   ├── Seller.swift
│   ├── RingLogEntry.swift
│   └── Rotation.swift             All rotation rules: ring, skip, break, reorder, new shift
├── Services/
│   ├── RotationStore.swift        Single source of truth; saves every change, keeps undo history
│   └── RotationPersistence.swift  File storage, plus an in-memory version for tests and previews
├── ViewModels/                    One per screen; turn model state into what the view shows
│   ├── RingViewModel.swift
│   ├── FloorViewModel.swift
│   └── Banner.swift               Banner and Stat types the views display
└── Views/                         SwiftUI only; read view models and call their actions
    ├── RootView.swift             The two tabs
    ├── Ring/                      RingView, NowRingingCard, SalesBoardView
    ├── Floor/                     FloorView, SellerEditorView
    └── Components/                Theme, BannerView, StatTile
RingRotationTests/
└── RotationTests.swift            Tests for the model, store and Ring view model
```

- **Model:** `Rotation` is a `Codable` struct. Every rule lives here as a `mutating` method, so it can be tested without any UI.
- **Store:** `RotationStore` (`@Observable`) holds the one `Rotation`. Every change goes through `perform { ... }`, which records undo and saves.
- **ViewModels:** `RingViewModel` and `FloorViewModel` (`@Observable`) share the store, so a change on one tab shows on the other at once. They expose read-only state and intent methods (`confirmRing()`, `skip()`, `addSeller()`, ...).
- **Views:** SwiftUI views hold no logic. They read view model properties and call its methods.

## Requirements

- A Mac with **Xcode 16** or newer (the project uses Xcode 16's folder-synced project format)
- iOS 17 or newer on the iPhone

## Run it on your iPhone

1. Clone the repo and open `RingRotation.xcodeproj` in Xcode.
2. Select the **RingRotation** target, open **Signing & Capabilities**, and choose your **Team** (sign in with your Apple ID under Xcode > Settings > Accounts if none is listed).
3. Change **Bundle Identifier** from `com.example.RingRotation` to something unique, such as `com.yourname.RingRotation`.
4. Plug in your iPhone, pick it as the run destination, and press **Run** (⌘R).
5. The first time, on the iPhone open **Settings > General > VPN & Device Management**, trust your developer certificate, and turn on **Developer Mode** if iOS asks.

With a free Apple ID the app stops opening after 7 days and needs to be run from Xcode again. A paid Apple Developer Program membership removes that limit and allows TestFlight.

## Tests

In Xcode press **⌘U**, or from the terminal:

```bash
xcodebuild test -project RingRotation.xcodeproj -scheme RingRotation -destination 'platform=iOS Simulator,name=iPhone 16'
```
