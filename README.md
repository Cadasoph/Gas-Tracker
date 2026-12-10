# Gas Tracker V1.3.1

Gas Tracker is a SwiftUI iOS app for comparing nearby fuel prices and managing vehicle information. This version includes Supabase email/password account creation and sign-in, plus the UC3 vehicle profile flow.

## Requirements

- A Mac with Xcode installed
- An iPhone simulator runtime (iOS 17 or later)
- XcodeGen
- Internet access so Xcode can download the Supabase Swift package

## Generate and open the Xcode project

The repository keeps `project.yml` as the Xcode project specification. The generated `GasSaver.xcodeproj` is intentionally excluded from Git.

1. Extract the project ZIP, or clone this repository.
2. Open Terminal in the project root—the folder containing `project.yml`.
3. Install XcodeGen if needed, then generate the project:

   ```sh
   brew install xcodegen
   xcodegen generate
   ```

4. Open the generated project:

   ```sh
   open GasSaver.xcodeproj
   ```

5. In Xcode, select the **GasSaver** scheme and an iPhone simulator running iOS 17 or later.
6. Let Xcode resolve the Swift packages, then press **Cmd+R** to build and launch the app.

## Create an account or sign in

The first screen offers **Sign In** and **Create Account**. Use an email address and password to create a user or sign in to an existing account. The app restores a valid Supabase session when it launches. To sign out, open the **Vehicle** tab and tap **Sign Out**.

If email confirmation is enabled for the Supabase project's Email provider, create the account, confirm the message in your inbox, return to Gas Tracker, and then sign in. New accounts appear in the Supabase dashboard under **Authentication → Users**.

## What is connected

- **Supabase Auth:** email/password account creation, sign-in, session restoration, and sign-out.
- **Vehicle profiles:** SwiftData storage on the device, filtered by the signed-in Supabase user ID. Vehicle records are not synced to Supabase or other devices.
- **Fuel map and trip information:** prototype/sample data. Live fuel-price feeds and turn-by-turn routing are not connected.

The app uses the Supabase **publishable** key in its client configuration. Never put a Supabase secret or `service_role` key in an iOS app or commit one to GitHub. If you later add remote user data, enable and verify Row Level Security policies for the relevant tables.

## Project layout

- `GasSaverApp/` — SwiftUI screens, Supabase session, and SwiftData vehicle feature
- `GasSaverCore/` — reusable fuel calculations and vehicle validation
- `project.yml` — XcodeGen specification for `GasSaver.xcodeproj`
- `Info.plist` — app settings and location permission text

## Troubleshooting

- **`xcodegen: command not found`:** run `brew install xcodegen`.
- **Xcode project file is missing:** run `xcodegen generate` from the directory containing `project.yml`.
- **The simulator only shows its Home Screen:** in Xcode, select the **GasSaver** scheme and simulator, then press **Cmd+R**.
- **Package resolution fails:** check your internet connection, then choose **File → Packages → Resolve Package Versions** in Xcode.
- **Sign-up asks you to confirm your email:** that is expected when email confirmation is enabled in Supabase.
