# Gas Saver (iOS)

Gas Saver is a SwiftUI and SwiftData iOS app (iOS 17+) with Supabase email/password sign-in and account creation. The signed-in Supabase user ID scopes the locally stored vehicle records.

## Layout

```
GasSaverCore/        Swift package: pure logic, no UI. Testable without a Mac.
  FuelType.swift         supported fuel types
  VehicleValidation.swift  UC 3 validation rules
  FuelMath.swift         range, fill-up cost, cost per mile, trip cost
GasSaverApp/         The iOS app (needs Apple's tools to build)
  GasSaverApp.swift      entry point and SwiftData container
  Session/               Supabase-backed session state
  Models/                SwiftData models (Vehicle)
  Services/              business logic per feature (VehicleService)
  Views/                 SwiftUI screens; RootTabView has a tab per use case group
project.yml          XcodeGen spec that generates the Xcode project
.github/workflows/   CI: runs package tests and builds the app on macOS
```

## Run on a Mac

1. Install Xcode and XcodeGen (`brew install xcodegen`).
2. From this repository root, run `xcodegen generate`.
3. Open `GasSaver.xcodeproj`, choose the GasSaver scheme and an iOS 17+ simulator, and press Run.
4. Let Xcode resolve the Supabase Swift package. Create an account in the app; if email confirmation is enabled, confirm the email from your inbox, return to the app, and then sign in.

The app is configured with the project's Supabase URL and publishable key. Never replace that key with a secret or service-role key.

## Working without a Mac

- Write code in any editor. Logic that goes in `GasSaverCore` can be tested anywhere
  the Swift toolchain runs (`cd GasSaverCore && swift test`).
- Push to GitHub. CI builds the full app on a macOS runner and shows compile errors.
- To run the app on a simulator you still need a Mac (teammate, lab, or cloud Mac):
  `brew install xcodegen && xcodegen generate && open GasSaver.xcodeproj`

## Adding your use case

1. Put pure logic and validation in `GasSaverCore` with tests.
2. Add a SwiftData `@Model` in `Models/` and list it in `.modelContainer(for:)`
   in `GasSaverApp.swift`.
3. Put data access in a `Services/` struct like `VehicleService`.
4. Build your screen in `Views/` and replace the matching `PlaceholderView`
   in `RootTabView.swift`.

## Shared pieces

- `VehicleService.activeVehicle()` returns the user's active vehicle.
  UC 7, UC 9, and UC 11 should use it.
- `SessionStore.userId` is the authenticated Supabase user UUID. Vehicle records are filtered to that ID.

## Open decisions (from the SRS)

Backend platform, station price data source, map provider, and the supported fuel
type list still need team agreement. Keep data access behind `Services/` so a
backend can replace SwiftData without rewriting screens.
