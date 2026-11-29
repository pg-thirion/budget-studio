# Ledger Google Play publishing pack

Prepared for **BuildMyApp**, support **gawiethirion0812@gmail.com**. The app is **Free**, category **Finance**, default language **English (United Kingdom)**. Source version: **0.1.4+5**; application ID: `com.pgthirion.budget_studio`.

Open `preview.html` for the gallery, or `preview-contact-sheet.jpg` for a single overview. `ledger-play-store-pack.zip` includes the assets, copy, source artwork and privacy website files. This is a store-listing pack; it does not contain a signed release bundle or mean that the app has passed Google review.

## Upload these files

| Play Console field | File | Details |
| --- | --- | --- |
| App name | `listing/en-GB/title.txt` | 30-character maximum |
| Short description | `listing/en-GB/short-description.txt` | 80-character maximum |
| Full description | `listing/en-GB/full-description.txt` | 4,000-character maximum |
| Release notes | `listing/en-GB/release-notes.txt` | First-release copy; 500-character maximum |
| App icon | `graphics/app-icon-512.png` | 512 × 512, 32-bit PNG, under 1 MB |
| Feature graphic | `graphics/feature-graphic-1024x500.png` | 1024 × 500, RGB PNG |
| Optional alternate feature graphic | `graphics/feature-graphic-goals-1024x500.png` | Choose one feature graphic, not both |
| Phone screenshots | `screenshots/phone/01-…07-*.png` | Seven, 1080 × 1920, portrait |
| 7-inch tablet screenshots | `screenshots/tablet-7-inch/01-…07-*.png` | Seven, 1440 × 2560, portrait |
| 10-inch tablet screenshots | `screenshots/tablet-10-inch/01-…07-*.png` | Seven, 1920 × 1080, landscape |

Use screenshot filename order. All screenshots are RGB PNG, 9:16 or 16:9, below 8 MB each. Each tablet class has more than the four-image minimum described in Google's large-screen guidance. `alt-text.csv` supplies descriptions of up to 140 characters, and `asset-manifest.json` records dimensions, file sizes and SHA-256 hashes. `graphics/logo-master.png` preserves the original high-resolution logo; upload the 512 px version as the store icon.

The screenshots render the actual production Flutter widgets at different logical viewport sizes, with the SDK's Roboto and Material icon fonts. The 10-inch layout includes the app's navigation rail. These are widget captures, not emulator or physical-device captures. The account, save status and all figures are fictional fixture state: screenshots do not verify authentication or cloud saving. No private data or live account was used. The source fixture is in `source/demo-workspace.json`.

Source checks and [Google's asset requirements](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) informed the dimensions and copy. [Listing text limits](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en) were also checked. The artwork avoids price claims; set **Free** in Console pricing. Once the same app is offered free, Google does not allow changing it to a paid download: see [pricing rules](https://support.google.com/googleplay/android-developer/answer/6334373?hl=en).

## Privacy page and GitHub Pages

The app now includes **More → Privacy policy**. The same disclosures are in `docs/privacy-policy.html`; `docs/index.html` provides a small support entry point. Both work without scripts, cookies, external fonts or a build step. The [public privacy policy](https://pg-thirion.github.io/budget-studio/privacy-policy.html) was published and verified to return HTTP 200 without authentication on 29 November 2026.

1. Review the policy against your real Supabase settings, log retention and deletion procedure. Do not publish claims you cannot fulfil.
2. For future updates, commit and push the reviewed changes to GitHub. The publishing branch is `android`.
3. In repository **Settings → Pages**, choose **Deploy from a branch**, select the branch containing these files, and select **/docs**. If you merge into the default branch first, use that branch instead.
4. Wait for the Pages deployment and open the policy URL while signed out. Confirm it returns the HTML policy, without authentication or geographic restrictions.
5. Only then enter `https://pg-thirion.github.io/budget-studio/privacy-policy.html` into Play Console. The corresponding support site will be `https://pg-thirion.github.io/budget-studio/`.

GitHub Pages is enabled for `android` → `/docs`. The repository was already public; its visibility was not changed. The `/docs` source avoids publishing the Vite application's root `index.html` as the policy site. GitHub Free requires a public repository for Pages; eligible paid plans can publish from private repositories. See [GitHub Pages setup](https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site).

Before making the repository public, review **all Git history**, not only the current files, for private financial data, credentials and material you do not want to disclose. The local filename check is not a history audit. No private repository content was sent to a public scanner.

## Complete the remaining Console declarations

- **App access:** the app requires sign-in. Create a dedicated reviewer account with fictional data. Supply working reusable credentials and clear sign-in instructions in Console. Do not put credentials in this pack or Git. Verify email confirmation and any access restrictions before review. [Review preparation](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en).
- **Data safety:** do not select “no data collected”. Source shows email/account identifiers and user-entered financial data sent to Supabase. Assess **Personal info → Email address / User IDs**, **Financial info → Other financial info**, and whether transaction descriptions constitute **Purchase history**. Cloud data is used for app functionality and account management. Classify user-entered text, support messages, service logs and any SDK collection under the applicable Console questions. These are a source-based starting point, not submitted answers. Verify whether provider processing qualifies for Google's service-provider sharing exception, actual required/optional collection, transport encryption, retention, regions and all release SDK behaviour. [Data safety guidance](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en).
- **Account deletion:** the policy supplies an email request contact. A dedicated, discoverable in-app deletion request path and an external deletion-request resource still need to be verified or implemented, together with a working process to delete the auth account and associated cloud budget. A privacy page alone is not proof of compliance. Do not mark deletion as implemented until requests can actually be fulfilled. [Account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en).
- **Ads and purchases:** no advertising, analytics or billing SDKs were found in the inspected mobile dependency list. The current app has no paid features in this pack. Confirm the final binary before answering **Contains ads: No** or publishing purchase declarations.
- **Financial features:** complete the required Financial features declaration honestly for budgeting and money management. The source reviewed does not connect bank accounts, lend, invest or move money. Do not select regulated services that the app does not provide. [Financial Services policy](https://support.google.com/googleplay/android-developer/answer/18265346?hl=en).
- **Audience and content rating:** choose the real intended audience and complete Google's questionnaire yourself. Do not copy an invented age rating. Choose supported countries and review the ZAR-only limitation before broad distribution.
- **Personal developer account testing:** if your account is subject to the newer personal-account rules, run a closed test with at least 12 opted-in testers continuously for 14 days before applying for production access. [Testing rules](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).

## APK and AAB: provided separately

Android release signing now reads a private upload key through the ignored `mobile/android/key.properties` file. The key and recovery credentials are stored outside the repository. Back up both securely. APK and AAB files are separate downloads, not embedded in this listing ZIP. Build instructions and standard output locations are in [mobile/README.md](../mobile/README.md).

Use Play App Signing for distribution. Confirm the permanent application ID, version code, current [target API requirement](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), release manifest and actual supported devices. See Flutter's [official Android release guide](https://docs.flutter.dev/deployment/android). An upload-key-signed APK cannot update an existing debug installation; export a backup before uninstalling the old app.

Before submitting, install the release build and verify account creation, confirmation, sign-in, isolation between two accounts, save/reload, conflicts, import/export, privacy navigation and the deletion process. Inspect phone and both tablet layouts on devices or emulators. This pack's widget tests and renders do not replace release-device or live-backend testing.

## Rebuild the assets

No app dependencies were added. Local tooling used: Flutter 3.50.1, Python 3.14, installed Pillow and Playwright/Chromium, and Windows System.Drawing. The supplied script uses Pillow only to inspect files; screenshots and brand typography are rendered by Flutter and Chromium.

From `mobile/` in PowerShell:

```powershell
$env:FLUTTER_ROOT = 'C:\path\to\flutter'
& "$env:FLUTTER_ROOT\bin\flutter.bat" test tool/capture_store_test.dart --reporter expanded
```

Capture dates follow the current Johannesburg month. To recreate this exact pack, retain the supplied captures; regenerating later uses new dates and fictional annual data. The screenshot tool never connects to Supabase. In this sandbox, the existing OneDrive test-asset folder could not be rebuilt; the verified run used `--no-pub --no-test-assets` with the already installed dependencies and explicit SDK fonts. A writable temporary `APPDATA` was also used for Flutter tooling state.

Then from the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ./play-store/source/export_images.ps1
python ./play-store/source/build_pack.py
```

The PowerShell command permits this reviewed script in that process only; it does not change the system execution policy. The script exports the original logo to 512 px and converts the captures to 24-bit RGB. The Python script renders the two feature graphics, builds the gallery, validates image dimensions and colour modes, listing limits, matching policy disclosures, responsive policy HTML and ZIP integrity, then creates the ZIP.

The feature background was generated for this pack; its editable typography and layout are in `source/feature-graphic.html`. The existing app logo was reused. The privacy website was published to GitHub Pages. No Play Console upload, app deployment, repository visibility change or full Git-history audit was performed.
