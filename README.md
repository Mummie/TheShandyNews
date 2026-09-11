[![Netlify Status](https://api.netlify.com/api/v1/badges/64c40a01-b841-4b39-b3ed-f4035ab562e7/deploy-status)](https://app.netlify.com/sites/blissful-bassi-52b61b/deploys)

# TheShandyNews

Source for **[sethhandy.com](https://sethhandy.com)** — my personal blog on
software engineering, AI workflows, and Tech Lead / Staff Engineer tips.

Built with [Hugo](https://gohugo.io/) and the
[terminal](https://github.com/panr/hugo-theme-terminal) theme (v4.2.5), deployed
on Netlify.

## Requirements

- **Hugo Extended ≥ 0.90** — the build is pinned to **0.164.0**
- Git (the theme is a submodule)
- [Netlify CLI](https://docs.netlify.com/cli/get-started/) — only for manual deploys

No Node or npm required.

## Getting started

```bash
git clone --recurse-submodules https://github.com/<you>/TheShandyNews.git
cd TheShandyNews
hugo server -D
```

Already cloned without `--recurse-submodules`? The theme directory will be empty
and the site will render nothing:

```bash
git submodule update --init --recursive
```

## Writing a post

```bash
hugo new posts/my-post-title.md
```

Then fill in the front matter and set `draft: false` to publish:

```yaml
---
title: "My Post Title"
date: 2026-09-11
author: "shandy"
description: "One-line summary — used for meta tags and list-page excerpts."
tags: ["leadership", "techlead"]
draft: false
---
```

Drafts are visible locally with `hugo server -D` and are excluded from
production builds.

## Photos

[`content/photos/`](content/photos/) is a Hugo page bundle: `index.md` plus the
images next to it. Drop in web-sized JPEGs (~2400px) and they appear in the
gallery automatically, sorted by filename. Hugo generates thumbnails and
lightbox-sized versions at build time.

Don't commit full-resolution originals, and don't put images in `resources/` —
that's Hugo's build cache and `hugo --gc` deletes it.

## Building

```bash
HUGO_ENV=production hugo --gc --minify   # output -> ./public
```

## Deploying

Pushing to `master` triggers a Netlify build and publish.

For a manual deploy, [`deploy.sh`](deploy.sh) builds the site, verifies it's
production-ready, and only then uploads it:

```bash
./deploy.sh              # validate, then deploy to production
./deploy.sh --dry-run    # validate only, never deploys
./deploy.sh --draft      # deploy to a Netlify preview URL
```

It checks that the theme submodule is present, that the build logs no errors or
missing layouts, that the expected routes and at least one post and one gallery
image exist, and that no drafts leaked into the output. Any failure exits
non-zero and nothing is published.

## Customizing

- Site config, menus and params: [`config.toml`](config.toml)
- CSS overrides: [`static/style.css`](static/style.css) — loaded after the
  theme's own stylesheets, so it wins the cascade
- Template overrides: [`layouts/`](layouts/) — mirror the theme's path rather
  than editing the submodule

More detail, including known rough edges, lives in [CLAUDE.md](CLAUDE.md).
