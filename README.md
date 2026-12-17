# GasTracker 1.3.2 (UC3 Pending Review)

GasTracker is a SwiftUI iPhone app for comparing nearby fuel prices, viewing station details, saving stations, tracking fill-ups, and managing vehicles. The app targets iOS 17+ and uses Supabase email/password authentication.

## Run in Xcode

1. On a Mac, open `GasSaver.xcodeproj`.
2. Choose the `GasSaver` scheme and an iOS 17+ simulator.
3. Let Xcode resolve the Supabase Swift package, then press **Run**.
4. For a physical iPhone, select your development team in **Signing & Capabilities**.

To regenerate the Xcode project after editing `project.yml`, install XcodeGen (`brew install xcodegen`) and run `xcodegen generate` from this folder.

## Add or update a vehicle

The vehicle form uses built-in dropdown lists for model year, make, and common models. Choose **Other** to type a make or model not on the lists. Enter fuel type, tank size, and MPG below; those values are not automatically filled in.

Choose a photo from the iOS photo library or keep the default vehicle illustration. A selected photo is stored locally with the vehicle in SwiftData and is not uploaded to Supabase.

Vehicle details are written to the signed-in user's `public.vehicles` row in Supabase when you save, and the Vehicle tab refreshes those records from Supabase when you sign in. Run [`supabase/vehicles.sql`](supabase/vehicles.sql) in **Supabase Dashboard → SQL Editor** to create or upgrade the table and set its per-user RLS policies. The app keeps a local SwiftData cache; selected photos remain on the device and are not uploaded.


## Prototype data

Station locations, prices, route state, and some spending/history content are sample data. Live station prices and turn-by-turn routing require separate data providers.
