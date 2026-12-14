---
description: "Use when creating or editing GitHub Actions, CI/CD checks, Flutter tests, or Android APK build and artifact workflows for JellyFit."
name: "JellyFit GitHub Actions"
applyTo:
  - ".github/workflows/**/*.yml"
  - ".github/workflows/**/*.yaml"
---

# CI/CD workflow guidance

- Run automated checks for pull requests and relevant pushes: install the Flutter SDK, resolve dependencies, run `flutter analyze`, and run `flutter test`. Fail the workflow when a required check fails.
- Keep Android APK building separate from validation when useful. Build and publish an APK artifact from the configured release branch or release event; inspect existing branch conventions rather than inventing a branch name.
- Keep workflows reproducible: use explicit Flutter/channel and action versions, dependency caching where supported, and non-interactive commands.
- Do not expose signing keys, Jellyfin credentials, or other secrets in workflow files, logs, or artifacts. Use repository secrets only when signing is explicitly configured; never make a signing secret a prerequisite for ordinary tests.
- Grant only the permissions each job needs. Avoid unnecessary write permissions and deployment behavior.
- Make artifact names, build variants, and retention understandable, and document how to obtain/run the APK and any release/signing limitations in `README.md`.
- Keep workflows aligned with the actual test suite and supported platforms. Do not claim a native/background flow is covered unless a corresponding test or documented device validation exists.
