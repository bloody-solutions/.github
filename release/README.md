# Release a product

- Use SemVer 2.0.0. Pick a patch for fixes, a minor for compatible features
  and a major for breaking changes. Describe migration steps in the changelog.
- Keep package versions in sync. Use a new tag such as `v1.2.3` or `v1.2.3-rc.1`.
- Run the shared Release workflow manually on main to rehearse without publishing.
- Check the archives for every supported OS and architecture before tagging.
- Push the tag on the tested commit. Never move a tag or replace an asset.
- A prerelease gets the prerelease flag. A failed target blocks publication.

## What gets built

| Profile | Packages |
| --- | --- |
| browser | Linux x64, Windows x64, macOS arm64 and macOS x64 |
| ide | Linux x64 and a platform-independent web bundle |
| linux | Bootable x86-64 Linux guest with source and build inputs |
| os | Bootable x86-64 BIOS guest |
| cli, tool, server | Linux x64 command or server with its runtime files |
| desktop, chat | Linux x64 app with its graphics runtime |

- See [plan.sh](plan.sh) for runner labels. Each profile lists packaged targets.
- The tag supplies the version. Each listed Blood manifest must match it exactly.
- Branch runs use the first manifest version or 0.1.0 as a test value.
- Archives include VERSION and REVISION. Windows uses ZIP. Other targets use tar.gz.
- Only a push creating a new tag can publish through the shared Release workflow.
- The final job checks the exact set of packages and the tag commit. It attaches
  SHA256SUMS to the release. Run `sha256sum -c SHA256SUMS` beside all archives.

## Connect a project

- Call [release.yml](../.github/workflows/release.yml) on tag pushes and manual runs.
- Set `profile` and list versioned package paths in `manifests`, separated by spaces.
- For tool and server builds, set `binary` to the executable name inside bin/.
- Allow contents write on the calling job. Validation and builds run read-only.
- For custom packaging, call [version.yml](../.github/workflows/version.yml) and
  make publication depend on its success and every platform check.

## Add a target

- Update the product's support list, build script and runner matrix together.
- Test on the target. Include the version, OS and architecture in each archive name.
- Pin the shared workflow to a reviewed commit. Rehearse after updating the pin.

## Why share this?

- Manual uploads work for one target but can miss a platform or reuse a tag.
- A shared check validates tags and package versions once. Projects with their
  own packaging can reuse that check and keep their native build steps.
