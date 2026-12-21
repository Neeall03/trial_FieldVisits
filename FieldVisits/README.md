# FieldVisits

A small offline-first visit logger for field agents. Visits are saved locally before the app tries to sync them, so they remain available after the app closes or connectivity drops.

## Features

- Today’s visit list and a form for shop name, outcome, and an optional note.
- An optional shop-front photo selected from the photo library, saved with the visit, and shown in its visit card.
- Core Data persistence on the device.
- A visible sync state for each visit and a retry action after failure.
- A local sync stub that simulates a dropped connection on the first attempt for each visit; retrying that visit succeeds. No real server or credentials are used.

## Demo

[Watch the live app recording from iPhone 17 Simulator](Demo/field-visits-demo.mov). This was recorded by operating the running app directly, not through the UI test.

## Architecture

- SwiftUI views render the visit list and form.
- `VisitsViewModel` coordinates view state, persistence, and sync actions.
- `VisitRepository` separates local storage from presentation; `CoreDataVisitRepository` implements it.
- `VisitSyncing` separates the sync behavior; `LocalSyncStub` is the fake endpoint used by the app.

## Run

Open `FieldVisits.xcodeproj` in Xcode, select the `FieldVisits` scheme and an iOS Simulator, then press **Run**. No store account or network connection is required.

To run the test suite from Terminal, use:

```sh
xcodebuild test -project FieldVisits.xcodeproj -scheme FieldVisits -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover saving and filtering today’s visits (including attached photo data), the simulated sync retry, and the main UI flow for logging a visit and retrying sync.

## What I’d improve next

Replace the local stub with a real API client and a durable background retry queue with backoff, while keeping the local visit available until the server confirms receipt.
