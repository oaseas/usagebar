# UsageBar 0.4.4

This release rebuilds UsageBar from the current source and corrects a reported mismatch in the v0.4.3 download, where a ZIP labelled 0.4.3 contained an app reporting version 0.4.0.

- Restores a verified public build with Check for Updates, optional automatic updates, and the weekly reset date/countdown added in v0.4.3.
- Starts fresh installations at 120 pt so the gauge is easier to find on small displays; existing saved widths and all five size choices are preserved.
- Validates the version, build, bundle identity, Intel and Apple Silicon architectures, signature, resources and executable inside the final ZIP before publication.
- Uses the version-independent installation instructions in the README.

If your current app is too old to offer Check for Updates, quit it and replace it using the latest Universal ZIP. Existing preferences are retained. macOS 13 or later is required.
