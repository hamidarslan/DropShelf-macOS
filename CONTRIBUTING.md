# Contributing to DropShelf

Thank you for helping improve DropShelf. Report reproducible defects and propose focused changes through [GitHub issues](https://github.com/hamidarslan/DropShelf-macOS/issues). For vulnerabilities, follow [SECURITY.md](SECURITY.md) instead of opening a public issue.

## Before submitting a change

1. Check for an existing issue or pull request. Describe the affected macOS version, build, and the expected and observed behavior.
2. Keep changes scoped. Do not include generated build folders, model weights, secrets, private files, unrelated edits or third-party assets without documented permission.
3. Build and test using the repository instructions. Include the relevant regression tests and an honest summary of results, including limitations. UI or drag changes require a live macOS check; synthetic fixtures alone are insufficient.
4. For dependencies or bundled binaries, document the pinned release/source, checksum, license notices, security implications and provenance.
5. Update [privacy](PRIVACY.md), [security](SECURITY.md), [third-party notices](THIRD_PARTY_NOTICES.md), the changelog and [release checklist](docs/RELEASE_COMPLIANCE.md) when your change affects them.

## Submitting a pull request

Use a small branch, meaningful commits and a clear PR description. Include screenshots only if they contain no personal or confidential material. Repository checks and verified commit signatures must pass before merging; do not bypass protections.

Submit only material you have the right to contribute under the repository's [MIT License](LICENSE), or identify separately licensed third-party material with its original terms. This policy does not transfer copyright or replace the MIT license. Keep applicable copyright and attribution notices.

Please follow the [community conduct guidelines](CODE_OF_CONDUCT.md).
