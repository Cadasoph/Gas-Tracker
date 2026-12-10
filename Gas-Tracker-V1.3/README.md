# Gas Tracker

GasTracker is an iOS application designed to help drivers locate nearby gas stations, compare fuel prices and estimated trip costs, navigate efficiently, and track fuel spending over time.

## Run the iOS app

The ZIP contains an XcodeGen spec rather than a checked-in `.xcodeproj`. On a Mac with Xcode installed, open Terminal in this folder and run:

```sh
brew install xcodegen
xcodegen generate
open GasSaver.xcodeproj
```

In Xcode, select the `GasSaver` scheme and an iOS 17+ simulator, allow Swift Package Manager to resolve dependencies, then press **Run**. The app includes Supabase email/password account creation and sign-in. If email confirmation is enabled in Supabase, confirm the address from your inbox, return to the app, and then sign in.

# GasTracker iOS Prototype

A native SwiftUI prototype inspired by the GasTracker presentation. It includes a MapKit station map with green, orange, and red fuel price markers, a fuel selector and sorted station list, station details, favorites, a simulated route state, fill-up history, and an editable vehicle form.

## Run it

1. Open `GasTracker.xcodeproj` in Xcode on a Mac.
2. Select an iPhone simulator (iOS 17 or later).
3. Press Run. No API keys or third-party packages are needed.

The station prices, locations, route banner, and fill-up history are sample prototype data. The map uses Apple MapKit. Connect a live fuel-price provider and routing service before using it for real trips. The current route action demonstrates the navigation state but does not provide turn-by-turn directions.
