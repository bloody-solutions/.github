# Publish documentation

Edit the Markdown in the project repository. Bloody Press checks the links and builds the site on every pull request. A successful build on `main` publishes to GitHub Pages. A failed build leaves the last deployment in place.

## Choose what to publish

- Start with a root `README.md`. It becomes the home page.
- Put new guides in `docs/`. Use relative Markdown links so readers can follow them on GitHub and on the site.
- For other paths, copy the project's preset into the root as `bloody.press` and add files to `include`. Use `assets` for screenshots.
- Use [the writing guide](https://bloody-solutions.github.io/bloody-press/docs/02-writing.html) for front matter, posts and drafts.
- A draft stays off the site. Anyone can still read its source in a public repository.

## Connect a project

1. Set the Pages source to **GitHub Actions** in the repository settings.
2. Copy [the caller](https://github.com/bloody-solutions/bloody-press/blob/main/.github/workflows/pages.yml) into `.github/workflows/pages.yml`. Pin the reusable workflow to the reviewed commit.
3. For a new project, add `bloody.press`. Set `title`, `base` and `repo` as shown in [the configuration guide](https://bloody-solutions.github.io/bloody-press/docs/01-start.html).
4. Check the build on a pull request. After merging, open the deployment URL and follow a link to a guide and back.
5. Link the new site from [the directory](README.md).

## Preview the shared design

Use Linux x86-64, Blood 0.0.30, Clang 19 and Make. Start in an empty directory. Replace the project name to test another repository.

```sh
git clone https://github.com/bloody-solutions/.github shared
git clone https://github.com/bloody-solutions/bloody-press engine
git -C engine checkout 683138c9b0e39963b053fec48ac67329e57aa826
git clone https://github.com/bloody-solutions/bloody-linux project
export BLOOD_CC=/usr/bin/clang-19
make -f shared/press/Makefile site PROJECT=bloody-linux
```

Open `project/_site/index.html`. The Make target applies the shared theme to the disposable engine checkout. It uses a local configuration first, then a shared preset, then a preset from Press.

## Why use Bloody Press?

- GitHub renders a README with no setup. Finding related guides depends on each author adding links.
- A hand-built Pages site gives full control over layout. It adds a second copy of the instructions to maintain.
- Press builds the navigation from the same Markdown. It requires a compiler on the runner and supports a subset of GitHub Markdown.

Check that every repository has a live home page, every included guide is reachable and links to headings and screenshots work. Try the colour selector in all three modes. With scripts disabled, the guides and navigation still work.
