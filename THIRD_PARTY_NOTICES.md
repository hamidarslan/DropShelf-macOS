# Third-party notices and attribution

DropShelf's original source and documentation are available under the [MIT License](LICENSE), copyright 2026 Arslan Hamid. Third-party components remain subject to their own terms.

## Distributed compression components

The complete notice index and license texts are in [Resources/CompressionTools/THIRD_PARTY_NOTICES.md](Resources/CompressionTools/THIRD_PARTY_NOTICES.md). They cover qpdf, libjpeg-turbo, Zopfli and Oxipng, including the libraries linked into DropShelf's verifier helpers. Pinned versions and source archive hashes are recorded in [sources.json](Resources/CompressionTools/sources.json).

This software is based in part on the work of the Independent JPEG Group.

## Optional on-device image segmentation

The BiRefNet model is not bundled with DropShelf.app or the disk image. The user can elect to download a pinned Core ML artifact for offline image processing.

- [BiRefNet upstream model card](https://huggingface.co/ZhengPeng7/BiRefNet/blob/e2bf8e4460fc8fa32bba5ea4d94b3233d367b0e4/README.md) declares MIT.
- [Core ML conversion recipe license](https://github.com/imperatormk/coreml-birefnet/blob/42fa0eb3a65efffb5a543af358f7a9a827c93d6e/LICENSE) is MIT.
- [Packaged artifact license](https://huggingface.co/avencera/birefnet-coreml-gpu/blob/be1968e77e87f67299736468a399f0149cc6d283/LICENSE) is MIT.
- [Upstream code license](https://github.com/ZhengPeng7/BiRefNet/blob/2713d1293ce8a923d5878f1f30177b78770bf24c/LICENSE) is included separately, with its original copyright wording. This code revision is distinct from the Hugging Face model revision.

The retained texts are available in [Resources/ModelLicenses](Resources/ModelLicenses). The declared licenses describe the artifacts; they do not establish training-data rights or constitute an endorsement by the respective authors.

## Platform and artwork

DropShelf uses native Apple macOS APIs. macOS, AppKit, SwiftUI, Core ML and Vision are Apple technologies; no affiliation or endorsement is implied. Apple-provided system assets and other third-party marks remain subject to applicable rights. The repository's [icon pack](DropShelf_Icon_Pack/README.md) and its asset provenance should be reviewed before any new commercial branding or distribution.

## Keeping this inventory current

Every dependency, asset, model version and distribution method change requires a fresh license and provenance check. See [release readiness](docs/RELEASE_COMPLIANCE.md) and the [reference and license verification record](docs/REFERENCE_AUDIT.md). No license, trademark registration, or legal certification is created by this notice.
