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

- Publish benchmark results against competing tools in each repository.
- Run the same workload on the same hardware for each tool.
- Include versions, hardware, commands and results with units.
- Show where we do better and where we fall short.

## Writing

- Use plain English.
- Lead with the main point.
- Keep one idea per bullet.
- Cut jargon, filler and repetition.

## Repository defaults

- Keep shared guidance and GitHub defaults in bloody-solutions/.github.
- Link to this guide from each repository's AGENTS.md and add its build and test commands.
- Inherit the shared pull request template and bug and feature forms.
- Add local templates only when a project needs different questions.
- Reuse the Blood workflow at a reviewed commit SHA. Keep project checks in Make.
- Run CI on pull requests and pushes to main. Cancel superseded work.
- Share setup, run independent checks in parallel and cache only public dependencies.
- Keep CI permissions read-only unless a job needs a specific write permission.
