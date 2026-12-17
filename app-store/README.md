# App Store submission assets

This directory contains public, sanitized assets and English (U.S.) metadata for Tessalytics.

## Screenshot set

`screenshots/en-US/6.9-inch/` and `screenshots/en-US/13-inch/` are taken from generated demo data by `ScreenshotCaptureTests`, in the order they should appear. The **Screenshots** workflow on GitHub Actions produces both sets; see `docs/testing.md`.

Apple accepts one to ten PNG or JPEG screenshots with no alpha channel. Check the current [screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) before uploading.

## Metadata

- `metadata/en-US.md` is the human-readable submission copy.
- `metadata/en-US.json` is the machine-readable source used for App Store Connect API updates.
- `metadata/testflight-en-US.md` contains the public-safe beta description and per-build testing focus.
- `review-notes.md` contains reviewer instructions and clearly marked placeholders for private review credentials and contact information.
- `review-questionnaire.md` prepares the App Privacy, age-rating, encryption, content-rights, pricing, and availability answers.
- `submission-status.md` records the current App Store Connect handoff and remaining private/account-level work.

Do not commit App Store Connect private keys, review credentials, server URLs, vehicle identifiers, routes, or addresses.

## Before submitting for review

1. Confirm the version number matches the selected build.
2. Confirm every screenshot still represents the shipping UI.
3. Publish `PRIVACY.md` at the privacy-policy URL.
4. Add App Review contact information.
5. Provide a dedicated sanitized Tessalytics Backend review server and expiring credential through App Store Connect—not this repository.
6. Complete the age-rating and app-privacy questionnaires.
7. Select the valid build, verify export compliance, and submit manually after a final review.
