# Compression tool notices

DropShelf bundles command-line tools for local file optimization. The helper binaries and source archive checksums are recorded in `manifest.json` and `sources.json`. These components retain their own licenses; DropShelf's MIT license does not replace them.

| Component | Version | Notices supplied |
| --- | --- | --- |
| qpdf | 12.4.2 | [Apache 2.0](licenses/qpdf-LICENSE.txt), [upstream NOTICE](licenses/qpdf-NOTICE.md) |
| libjpeg-turbo / jpegtran | 3.2.0 | [License summary and BSD text](licenses/libjpeg-turbo-LICENSE.md), [IJG README and license](licenses/libjpeg-turbo-README.ijg) |
| Zopfli | 1.0.3 | [Apache 2.0](licenses/zopfli-COPYING) |
| Oxipng | 10.2.1 | [MIT](licenses/oxipng-LICENSE), [dependency notices](licenses/oxipng-10.2.1-dependency-notices.txt), [inventory](licenses/oxipng-10.2.1-dependency-inventory.json) |

This software is based in part on the work of the Independent JPEG Group.

The DropShelf-written `pdf-verify` and `image-verify` helpers link with some of the above libraries; the same notices apply. The system zlib, Apple SDK frameworks and native libraries are provided by macOS, not distributed here as separate third-party executables.

The qpdf source build removes non-license generator-attribution comments from bundled shell-completion text. No change to completion behavior or license terms is intended.

The Oxipng notices are a conservative superset of every third-party crate in the published 10.2.1 lockfile (75 packages and 155 text files). This includes development, optional, build and platform-specific entries; it does not assert that every entry is linked into the released macOS binary. The pinned release workflow and manifest are the reference for that binary; a binary-specific component inventory should be completed before commercial release. On any version change, regenerate the notices rather than reusing an old bundle.
