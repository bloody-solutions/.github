# Bloody Solutions

- Compare each alternative's strengths and weaknesses. Say what you'll improve and how you'll measure it.
- Use Blood end to end, including tests, benchmarks, builds, releases and scripts. No Python or Bash, even inline in CI.
- Use vertical slices where possible. Keep each feature's code and tests together.

## Writing

- Lead with the main point in plain English. Cut repetition and keep one idea per bullet.
- Skip obvious UI instructions in docs. Don't repeat button labels or walk through menus. Explain limits, risks, shortcuts and what happens to data.
- Cap every file at 100 lines, including \*.md. Markdown without diagrams has a 50-line cap.
- Show or link two GitHub Mermaid views in each README. C1 shows people and external systems. C2 shows apps, processes and data stores. Label connections and update both with the code.
- Count blank lines and comments. Split longer files by topic, e.g. `docs/build.md` and `docs/testing.md`.

## Benchmarks

- If other tools solve the same problem, benchmark them in CI on the same hardware and workload.
- Link `BENCHMARKS.md` from the README. Update its charts and exact results table together after each successful CI run on the default branch.
- Keep the last successful results if a run fails.
- Use one GitHub-rendered Mermaid chart per metric with a labelled series per solution. Never use screenshots or exported charts.
- Use the same axes, scale and units. Label each metric "Lower is better" or "Higher is better" in charts and tables.
- Include versions, hardware and units. Show where we lead and where we fall short.
- Automate setup, measurement, checks and reporting in one Blood script for local runs and CI. Link it and show one command.

## Versions and releases

- Use [SemVer 2.0.0](https://semver.org/). Bump MAJOR for breaking changes, MINOR for compatible features and PATCH for compatible fixes.
- Define public APIs and CLIs in the README. List supported OS and CPU pairs separately from build hosts. Identify platform-independent products.
- Tag the tested commit as `vX.Y.Z`. Match versions in manifests and binaries. Mark previews like `v1.2.0-rc.1` as pre-releases.
- Build and test every supported target from the tag. Block publication if any target fails or is missing.
- Publish one GitHub Release per version with a package or image per target. Publish platform-independent products once.
- Include product, version, OS and architecture in asset names. List all targets covered by universal packages.
- Summarise changes and migration steps. Never replace a published tag or asset.

## UI and UX

- Give docs the look of 1990s horror film posters. Use bold titles, deep shadows and blood-red accents on black and bone white.
- Keep grain and distressed type out of body text, code, tables and charts.
- Ship working controls and test user flows end to end.
- Offer a theme switcher with System, Dark and Light. Remember the choice. Only System follows OS changes in real time.
- Match the favicon to the active theme on load and on change. Test all three modes, live OS changes and reloads.

## Repository defaults

- Add GitHub topics for language, purpose and domain. Set Website to the live docs site and check the link.
- Never link Website to a README, repository or preview. If no docs site exists, leave Website blank and flag it.
- Keep shared guidance and defaults in bloody-solutions/.github. Link this guide from each AGENTS.md alongside build and test commands.
- Inherit the shared pull request template and bug and feature forms. Only add local templates for project-specific questions.
- Pin the shared Blood workflow to a reviewed SHA. Keep checks in Make. Run CI on PRs and pushes to main. Cancel superseded runs.
- Share setup, parallelise independent checks and cache only public dependencies. Keep CI read-only unless a job needs specific write access.
