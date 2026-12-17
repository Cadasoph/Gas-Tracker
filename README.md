# GasTracker 1.3.2 (UC3 Pending Review ...)

GasTracker is an iOS app prototype for finding nearby gas stations, comparing fuel prices, tracking fuel expenses, and managing vehicle information.

## Features

- **Sign in and account creation:** Uses Supabase email and password authentication.
- **Vehicle profiles:** Add, update, and select vehicles. Built-in dropdowns include common makes and models; choose **Other** to enter an item that is missing.
- **Vehicle details:** Enter the model year, fuel type, tank capacity, and combined MPG.
- **Vehicle photos:** Choose a photo from the iOS photo library or use the app’s default vehicle illustration. Photos are stored on the device.
- **Fuel station map:** Displays nearby station markers and station details.
- **Saved stations and history:** Includes prototype screens for saved stations, fill-up history, and spending.

> Station locations and prices, route guidance, and some history and spending details are sample prototype data. They are not live fuel prices or turn-by-turn navigation.

## Technology

- Swift and SwiftUI
- iOS 17 or later
- MapKit
- SwiftData for local vehicle data and photo storage
- Supabase for authentication and vehicle records
- XcodeGen for generating the Xcode project

## Requirements

- A Mac with Xcode installed
- An iPhone simulator runtime for iOS 17 or later
- XcodeGen
- An internet connection for Supabase sign-in and vehicle syncing

Install XcodeGen if needed:

```sh
brew install xcodegen
```

## Run the app

From the project folder, generate and open the Xcode project:

```sh
xcodegen generate
open GasSaver.xcodeproj
```

In Xcode:

1. Select the `GasSaver` scheme.
2. Select an iOS 17 or later iPhone simulator.
3. Allow Xcode to resolve the Supabase Swift package.
4. Press **Run**.

To run on a physical iPhone, select your Apple development team under **Signing & Capabilities**.

## Supabase setup

### 1. Configure email authentication

In your Supabase project, enable the Email provider under Authentication settings. If email confirmation is enabled, new users must confirm their email before signing in.

### 2. Create the vehicles table

Before saving vehicles, open **Supabase Dashboard → SQL Editor** and run:

```text
supabase/vehicles.sql
```

The script creates or upgrades `public.vehicles`, adds a unique `vehicle_id`, and configures row-level security policies so authenticated users can access their own vehicle records.

### 3. Check saved data

- New accounts appear in **Authentication → Users**.
- Saved vehicle details appear in **Table Editor → vehicles**.

The app uses the signed-in user’s ID for vehicle records. The database’s row-level security policies restrict each user to their own records.

### 4. Supabase keys

The Supabase project URL and publishable key are configured in:

```text
GasSaverApp/Services/SupabaseService.swift
```

Use a **publishable** key in the iOS app. Never put a Supabase service-role or secret key in the app or repository.

## Vehicle data and photos

The current vehicle form uses built-in dropdown lists for common makes and models. Select **Other** to enter a make or model that is not listed. Fuel type, tank size, and MPG are entered in the form.

Vehicle details are synced to Supabase and cached locally with SwiftData. Vehicle photos stay on the device; they are not uploaded to Supabase.

## Project layout

```text
GasSaverApp/
  Session/       Supabase session and sign-in state
  Models/        SwiftData vehicle model
  Services/      Supabase and vehicle data services
  Views/         Authentication, vehicle, and app screens
GasSaverCore/    Fuel types, validation, and fuel calculations
supabase/        SQL setup for the vehicles table and policies
project.yml      XcodeGen project configuration
Info.plist       App configuration and location permission text
```

## Troubleshooting

- **`fatal: not a git repository`:** Open Terminal in the cloned `Gas-Tracker` repository folder. An extracted ZIP folder by itself does not contain Git’s `.git` data.
- **Vehicle save reports a missing `vehicle_id`:** Run `supabase/vehicles.sql` in the Supabase SQL Editor, then try again.
- **The app asks for email confirmation:** Confirm the address using the email from Supabase, then return to the app and sign in.
- **The simulator shows the home screen:** In Xcode, confirm the `GasSaver` scheme and an iPhone simulator are selected before pressing **Run**.
