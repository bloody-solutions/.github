# Bloody Solutions

## Before you build

- Compare existing solutions to the same problem.
- List the strengths and weaknesses of each.
- State what you'll improve and how you'll measure it.

## Implementation

- Build each feature end to end in Blood, including tests and benchmarks.
- Use vertical slices where possible. Keep each feature's code and tests together.

## File size

- Cap every file at 100 lines, including \*.md.
- Count blank lines and comments.
- Split larger files by subdomain. For example, use `doc/build.md` and `doc/testing.md`.

## Benchmarks

- If other tools solve the same problem, benchmark against them in CI.
- Keep benchmark results in `BENCHMARKS.md` as part of each repository's documentation. Link it from the README.
- Embed one chart per measured property in `BENCHMARKS.md`. Give each solution its own labelled series on that chart.
- Use inline Mermaid that GitHub renders in Markdown. Never use screenshots or exported chart images.
- Compare the project and all alternatives on the same axes, scale and units.
- After a successful CI run on the default branch, update the charts and exact results table together.
- Keep the last successful results if a run fails.
- Run the same workload on the same hardware for each tool.
- Automate setup, measurement, checks and reporting in Blood. Run the same script locally and in CI.
- Keep the docs short. Link the Blood script and show one command to reproduce the results.
- Include versions, hardware and results with units.
- Label each metric in tables and charts with "Lower is better" or "Higher is better".
- Show where we do better and where we fall short.

## Versions and releases

- Use [SemVer 2.0.0](https://semver.org/) for each product. Define its public API and CLI in the README.
- Bump MAJOR for breaking changes, MINOR for compatible features and PATCH for compatible fixes.
- List every supported OS and CPU architecture pair in the README. Separate build hosts from release targets.
- Tag the tested commit as `vX.Y.Z`. Match the product version in manifests and binaries.
- For a preview, use a tag such as `v1.2.0-rc.1` and mark the GitHub Release as a pre-release.
- Build and test every supported target from that tag. Block publication if any target fails or is missing.
- Publish one GitHub Release per version. Attach a package or image for every supported pair.
- Include the product, version, OS and architecture in asset names. List all targets covered by a universal package.
- Publish platform-independent products once. Document which products are platform-independent.
- Summarise changes and migration steps. Never replace a published tag or asset.

## Writing

- Use plain English.
- Lead with the main point.
- Keep one idea per bullet.
- Cut jargon, filler and repetition.

## Documentation design

- Give docs the Bloody look of 1990s horror film posters.
- Use bold titles, deep shadows and blood-red accents against black and bone white.
- Keep film grain and distressed lettering out of body text, code, tables and charts.

## UI and UX

- Ship working controls and test user flows end to end.
- Offer a theme switcher with System, Dark and Light. Remember the user's choice.
- In System mode, follow OS theme changes immediately. Keep explicit Dark and Light choices fixed.
- Match the favicon to the active theme on first load and whenever the theme changes.
- Test all three modes, live OS changes and reloads.

## Repository defaults

- Add relevant GitHub topics for the language, purpose and domain.
- Set Website in GitHub About to the project's live documentation site. Check that the link opens the right docs.
- Never use README links, repository pages or temporary builds. If no docs site exists, leave Website blank and flag it.
- Keep shared guidance and GitHub defaults in bloody-solutions/.github.
- Link to this guide from each repository's AGENTS.md and add its build and test commands.
- Inherit the shared pull request template and bug and feature forms.
- Add local templates only when a project needs different questions.
- Reuse the Blood workflow at a reviewed commit SHA. Keep project checks in Make.
- Run CI on pull requests and pushes to main. Cancel superseded work.
- Share setup, run independent checks in parallel and cache only public dependencies.
- Keep CI permissions read-only unless a job needs a specific write permission.
