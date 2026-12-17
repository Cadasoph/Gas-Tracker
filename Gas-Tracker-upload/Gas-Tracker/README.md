# Gas Tracker

GasTracker is an iOS application designed to help drivers locate nearby gas stations, compare fuel prices and estimated trip costs, navigate efficiently, and track fuel spending over time.

# GasTracker iOS Prototype

A native SwiftUI prototype inspired by the GasTracker presentation. It includes a MapKit station map with green, orange, and red fuel price markers, a fuel selector and sorted station list, station details, favorites, a simulated route state, fill-up history, and an editable vehicle form.

## Run it

1. Open `GasTracker.xcodeproj` in Xcode on a Mac.
2. Select an iPhone simulator (iOS 17 or later).
3. Press Run. No API keys or third-party packages are needed.

The station prices, locations, route banner, and fill-up history are sample prototype data. The map uses Apple MapKit. Connect a live fuel-price provider and routing service before using it for real trips. The current route action demonstrates the navigation state but does not provide turn-by-turn directions.
