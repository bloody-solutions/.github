# Release a product

- Use SemVer 2.0.0. Pick a patch for fixes, a minor for compatible features
  and a major for breaking changes. Describe migration steps in the changelog.
- Keep package versions in sync. Use a new tag such as `v1.2.3` or `v1.2.3-rc.1`.
- Run the workflow manually to rehearse without publishing.
- Check the archives for every supported OS and architecture before tagging.
- Push the tag on the tested commit. Never move a tag or replace an asset.
- A prerelease gets the prerelease flag. A failed target blocks publication.

## Add a target

- Update the product's support list, build script and runner matrix together.
- Test on the target. Include the version, OS and architecture in each archive name.
- Pin the shared workflow to a reviewed commit. Rehearse after updating the pin.

## Why share this?

- Manual uploads work for one target but can miss a platform or reuse a tag.
- A shared check validates tags and package versions once. Projects with their
  own packaging can reuse that check and keep their native build steps.
