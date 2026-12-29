# Contributing to MusicXFlow

MusicXFlow has an integrated prototype interface; native library discovery, persistence, and device validation are still pending. Documentation corrections, reproducible bug reports, and implementation proposals are welcome. Check the [specification index](docs/README.md) before starting a change.

## Reporting problems

For a documentation problem, identify the file or requirement and explain the inconsistency. For an application bug, include reproduction steps, expected and actual behavior, app version, device, and OS version. Remove personal paths, metadata, and credentials from logs. Share audio fixtures only when you have permission to redistribute them.

Describe proposed changes in an issue when they affect platforms, product behavior, dependencies, or licensing. Small corrections can go directly into a pull request. Issues and pull requests should use English; reports in Spanish are also welcome.

## Making changes

1. Work on a branch or fork. Branch names such as `docs/coding-standards` or `fix/queue-restoration` should describe the change.
2. Follow the [coding standards](docs/coding-standards.md) and update affected requirements and examples together.
3. Run the checks that apply to the change in the [testing strategy](docs/testing-strategy.md). State any checks you could not run and why.
4. Open a pull request describing the problem, resulting behavior, validation, and remaining limitations. Reference requirement IDs when applicable.

Local branches do not have to be pushed. Push a branch or use a fork when you want to submit a pull request. Keep changes focused; unrelated cleanup belongs in another change. Commit messages should describe the result, for example `docs: define coding standards`.

## Current development status

The Flutter application runs with an empty library until native discovery is implemented; the [interface integration inventory](docs/interface-integration.md) lists what remains. Code changes must pass the commands and CI gates in the [testing strategy](docs/testing-strategy.md). Documentation contributions should check relative links, anchors, requirement references, and consistency. Do not report tests, device checks, or builds as passed without running them.

The audio engine prototype gates adoption of the engine. Repository setup, documentation, and work independent of that decision can proceed while the prototype is evaluated.

## Licensing

Submit only material you have the right to contribute. Contributions to MusicXFlow are provided under `GPL-3.0-or-later`; copyright remains with the contributor. Preserve existing authorship and third-party notices. Do not add signing keys, credentials, or audio you cannot redistribute.
