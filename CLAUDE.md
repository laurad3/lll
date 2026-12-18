# lll

Personal website and a playground for learning/testing new things.
Keep the setup simple.

Commands, project structure and the branch/deploy workflow are in the README:
@README.md

## Stack
- Astro (static output, built on Vite), no UI framework
- TypeScript: `astro check` type-checks (.ts and .astro); Astro strips types
  without checking. TypeScript is pinned to 6.x because @astrojs/check doesn't
  support 7 yet.
- Plain modern CSS – no Sass

## Conventions
- Pages live in src/pages/ and wrap their content in src/layouts/Base.astro.
- Frontmatter (between `---`) runs at build time in Node; its output is fixed
  until the next build. `<script>` tags run in the browser: no Node APIs
  (`process`, `fs`) there. Prefer build-time code; add a `<script>` only for
  things that must change per visit or respond to the user.
- Global CSS lives in src/styles/ (imported once in Base.astro); every file
  except main.css wraps its rules in an @layer declared in main.css.
  Colours/spacing/type come from tokens.css. Component-only styles can go in a
  scoped `<style>` block in the .astro file.
- No TypeScript enums (erasableSyntaxOnly) – use union types.

## Deployment
- GitHub Pages via .github/workflows/deploy.yml on push to `main`.
- Site is served from /<repo>/. `base` in astro.config.mjs comes from the
  BASE_PATH env var (set by the deploy workflow; `/` locally) – don't hard-code it.
- Astro adds the base to bundled CSS/JS, but NOT to `<a href>` links or files
  in public/ referenced from templates. Build those URLs with `withBase()` from
  src/utils/url.ts, e.g. `href={withBase('about/')}`. Never write `/about`.
