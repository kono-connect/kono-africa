# KONO Android — Connecting Africa

Android Studio project for the first KONO Android client shell. It packages the current KONO mobile-first interface as local app assets inside an Android application, while the Supabase JavaScript client connects to the existing KONO backend over HTTPS.

## Project identity
- App: KONO
- Tagline: Connecting Africa. Creating Opportunities.
- Initial markets: The Gambia and Sierra Leone
- Application ID: `com.kono.africa`
- Version: `0.8.0` (development build)

## Build
Open this folder in Android Studio (Giraffe or newer), allow Gradle sync, then choose **Build > Build Bundle(s) / APK(s) > Build APK(s)**. The APK is normally created under `app/build/outputs/apk/debug/`.

Requirements: Android SDK Platform 35, Android Gradle Plugin 8.7.3, Java 17 or newer, and internet access for dependency resolution. The project uses AndroidX WebKit 1.12.1. This workspace did not include Android SDK/Gradle build tools, so no APK has been compiled or device-tested here.

## Backend
The app uses the KONO Supabase project configuration in `app/src/main/assets/config.js`. The publishable key is intended for client use; database security must rely on correctly tested Row Level Security. Never put a service-role key in this app.

## Current scope and limitations
This is an early Android app shell around the existing mobile-first KONO client, not a finished production app. Android local assets are served through AndroidX WebViewAssetLoader at the HTTPS appassets origin so browser authentication and Supabase network requests do not run from a `file://` origin. The business-registration and listing flows refresh the Supabase session before using the authenticated user ID. New shared listings are explicitly published (the database default is draft), and listing creation now supports optional prices in GMD, SLE or USD. It currently includes the existing account, listing discovery, business registration, saved listings, messaging, reporting and admin UI/code paths. Some functions depend on database policies, existing Supabase schema, and real user-generated data. Sample listings are demonstrations, not real offers. There is no native push notification integration, image upload/storage workflow, payment system, app-store signing, or production security review yet.

Before public release: restore email confirmation and configure reliable SMTP, review/test every RLS policy, add privacy/terms and moderation processes, verify business onboarding and listings end-to-end, and complete Android QA.


## Version 0.4.0 — image uploads

- Listing creation supports up to four JPG, PNG, or WebP photos (5 MB each).
- Business registration supports one business logo/photo (5 MB).
- Images are stored in the Supabase Storage bucket `kono-media`; public URLs are attached to `listings.image_urls` and `business_profiles.logo_url`.
- Android WebView now supports the system document picker for image selection.

### Required one-time backend setup
Run `storage-setup.sql` in the Supabase SQL Editor. It creates/configures the `kono-media` bucket and policies. Public read access is intentional so listing photos can be displayed to visitors; uploads, updates, and deletes are restricted to the authenticated user's own folder.

### Validation status
JavaScript syntax and project archive integrity can be checked locally. A full Android APK build and live Supabase Storage test have not been performed in this environment.


## Version 0.5.0 — public business directory

- Added a public business directory backed by `business_profiles`.
- Added business search across name, category, description, town and country.
- Added country filtering for The Gambia and Sierra Leone.
- Business cards display a logo/photo, category, location and public contact links when provided.
- Newly saved business profiles refresh the directory.

Validation: JavaScript syntax, Android manifest XML and ZIP integrity checked. The Android APK and live Supabase directory query still require a real Android build and backend/device test.


## Version 0.6.0 — member profiles and listing reviews

- Added a signed-in member profile editor for full name, phone, country, town/city and account type, backed by the existing `profiles` table.
- Added a Reviews action to community listing cards.
- Members can view published reviews and submit a 1–5 star rating with an optional comment.
- The existing database uniqueness rule limits each member to one review per listing; users cannot review their own listings.
- Uses the existing `profiles` and `reviews` tables; no additional SQL migration is required.

Validation: JavaScript syntax, HTML structure, Android manifest XML and archive integrity checked locally. Live Supabase permissions, full review flow, and APK/device testing remain unverified. The profile table's existing RLS permits each member to manage only their own profile; public profile browsing is intentionally not enabled.

## Version 0.7.0 — Android packaging and file-picker refinement

- Updated the Android application version metadata to 0.7.0 (versionCode 7).
- Added a native KONO launcher icon and application icon metadata.
- Updated the Android image picker to respect whether the web form requests one image or multiple images, rather than always enabling multi-select.
- Kept the Android WebView on the HTTPS app-assets origin, with cleartext traffic disabled and local file access disabled.

Validation: JavaScript syntax, XML well-formedness, Android manifest references, and ZIP integrity checked locally. A full Gradle/APK build and real-device test remain outstanding because this environment has no Android SDK or Gradle installation.


## Version 0.8.0 — Android photo picker and navigation hardening

- Uses WebView's accepted file-input types when opening the Android system picker, with a safe image-picker fallback.
- Supports the app's one-image business logo input and multi-image listing input separately.
- Enables access to system-granted `content://` photo URIs so selected images can actually be read by the WebView upload form; ordinary file access remains disabled.
- Clears the pending file callback before delivering picker results, reducing the chance of duplicate callback delivery.
- Updated Android version metadata to 0.8.0 (versionCode 8).

Validation: JavaScript syntax, XML well-formedness, and project archive integrity checked locally. Android compilation and real-device photo upload still require Android SDK/Gradle build tools and a configured Supabase Storage bucket.


## Version 0.9.0 — account session controls

- Added a visible Log out action for authenticated members.
- Account navigation now consistently switches between signed-in and signed-out controls when sessions are restored, created, changed, or ended.
- Successful sign-in and sign-up (when Supabase returns an active session) close the authentication dialog and update account controls immediately.
- Sign-out clears the local Supabase session and hides member-only navigation and admin access.

Validation: JavaScript syntax, Android XML well-formedness, and project archive integrity checked locally. No live authentication test or Android APK build has been performed.


## Version 0.10.0 — upload rollback and seller contact flexibility

- Added cleanup for images uploaded to Supabase Storage when the related business-profile or listing database save fails. This prevents avoidable orphaned files after failed submissions.
- Changed the listing contact field to accept either a phone number or email address, which better supports sellers who prefer phone/WhatsApp contact.
- Updated Android development version metadata to 0.10.0 (versionCode 10).

Validation: JavaScript syntax, XML well-formedness, manifest/resource references, and archive integrity checked locally. These changes have not been live-tested against Supabase or compiled into an APK.

## Remote APK build workflow

The repository includes `.github/workflows/android-apk.yml`. After the project folder is committed to the `main` or `master` branch of GitHub, the workflow can build a debug APK on GitHub Actions and publish it as a downloadable workflow artifact. It can also be started manually from the repository's Actions tab. This is an unsigned debug APK for testing, not a Play Store release; a production signing key must be created and kept private by the project owner.


## Version 0.10.0 — build handoff

- Aligned the Android Gradle `versionName` with the 0.10.0 development release and versionCode 10.
- The GitHub Actions workflow is stored at the repository root in `.github/workflows/android-apk.yml` (not inside the Android project folder), so GitHub can detect it.
- The workflow builds a debug APK with Gradle 8.9, Android Gradle Plugin 8.7.3, Java 17, and Android SDK 35, then uploads it as a workflow artifact.
- This debug APK is for testing only. It is not signed for Play Store distribution.
