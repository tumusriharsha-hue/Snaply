# Snaply

Snaply is a local-first SwiftUI iOS app for viewing and organizing screenshots from the user’s Photos library.

## Requirements

- Xcode with an iOS 17 SDK or later
- A simulator or iOS device with Photos access for functional testing

## Run

1. Open `Snaply.xcodeproj` in Xcode.
2. Select the `Snaply` scheme.
3. Build and run on a simulator or device.
4. Grant Photos access when prompted. Limited Photos access is supported.

The project has no backend, API key, cloud service, or local secret configuration requirement.

## Privacy

Snaply fetches screenshot assets through PhotoKit and stores only local organization metadata in SwiftData. Screenshot images are shared only through an explicit system share-sheet action.

## Pre-push check

Run:

```sh
scripts/pre-push-check.sh
```

To include an Xcode build check when the environment has a simulator runtime:

```sh
SNAPLY_RUN_XCODE_CHECKS=1 scripts/pre-push-check.sh
```

Install the optional Git hook with `scripts/install-pre-push-hook.sh`.
