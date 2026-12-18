# lll

My personal website, and a playground for learning and trying out new things.

Built with [Astro](https://astro.build), TypeScript and plain modern CSS, with no UI framework.
Hosted on GitHub Pages.

## Getting started

You'll need a recent LTS version of [Node.js](https://nodejs.org).

```bash
npm install
npm run dev
```

Then open http://localhost:4321.

## Commands

| Command | What it does |
|---|---|
| `npm run dev` | Starts the dev server with hot module replacement |
| `npm run build` | Type-checks with `astro check`, then builds the site into `dist/` |
| `npm run check` | Only type-checks `.ts` and `.astro` files |
| `npm run preview` | Serves the built `dist/` folder locally, to check a build before deploying |

## Project structure

```
astro.config.mjs        Astro config (sets the base path for GitHub Pages)
src/
  pages/
    index.astro         The home page – each file in pages/ becomes a page
  layouts/
    Base.astro          Shared <head>, header and footer for every page
  utils/
    url.ts              withBase() – builds links that include the base path
  styles/
    main.css            Declares the @layer order and imports the rest
    reset.css           Modern CSS reset
    tokens.css          Colours, typography and spacing as custom properties
    base.css            Default styles for plain HTML elements
    layout.css          Page structure (header, main, footer)
    components.css      Reusable UI pieces
public/                 Copied as-is into the build (favicon, etc.)
.github/workflows/
  deploy.yml            Builds and deploys to GitHub Pages
```
## Branches and deployment

- Day-to-day work happens on `development`.
- Merging into `main` deploys the site via GitHub Actions (`.github/workflows/deploy.yml`).
- For the deploy to publish, set **Settings → Pages → Source** to **GitHub Actions**
  in the repository.

GitHub Pages serves the site from `/<repo-name>/`. The workflow passes that path
to Astro through the `BASE_PATH` environment variable, so nothing needs to be
hard-coded. Locally the site runs at `/`.
