# Third-party licenses

The Flutter scaffold has been initialized. The versions in [architecture.md](docs/architecture.md#pinned-technical-baseline) are proposed dependencies, and no application artifacts have been audited yet. This document is not a completed release inventory.

## Release inventory

Before distributing a binary, replace this status with an inventory of the components actually included in that binary. Record each component's name, exact version or native build revision, license, copyright notices, source location, and any patches. Include required license texts in the distribution and make them available offline in the app.

Cover transitive Dart packages, the Flutter engine, SQLite, libmpv, FFmpeg, and their bundled components. The proposed banner integration also requires separate inventory and license compatibility review of the Flutter ad plugin, native ad SDKs, and consent SDKs; these are not approved by selecting an open-source wrapper. `pubspec.lock` alone does not describe native binary contents.

Keep corresponding sources and build scripts for the exact native artifacts distributed, including instructions for replacing libraries where required. Follow [release and licensing](docs/release-and-licensing.md) before publishing.
