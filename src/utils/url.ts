// Builds a URL inside the site, including the GitHub Pages base path.
// Astro doesn't add the base to links or /public files in templates,
// so use this for every internal link: withBase('about/') → '/<repo>/about/'.
const base = import.meta.env.BASE_URL.replace(/\/?$/, '/') // always ends in '/'

export function withBase(path = ''): string {
  return base + path.replace(/^\//, '')
}
