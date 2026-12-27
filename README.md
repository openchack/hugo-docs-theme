# hugo-docs-theme

The shared Hugo theme behind the openchack docs sites
([xscan.openchack.com](https://xscan.openchack.com),
[openchack.com](https://openchack.com)). It is a thin layer over
[hugo-book](https://github.com/alex-shpak/hugo-book) that adds:

- a top bar with the site logo (or a text wordmark), the main menu, and a
  light/dark toggle that remembers the choice;
- a dark palette (`theme-docs-dark`), the default unless the site picks
  `light` or `auto`;
- a raw-Markdown copy of every page (`index.md`, linked as "View as
  Markdown") and an [llms.txt](https://llmstxt.org) index for AI assistants;
- schema.org JSON-LD (WebSite, SoftwareApplication or Organization,
  breadcrumbs), Twitter cards, a web manifest and a robots.txt that points at
  the sitemap;
- "Report an issue" and "View page source" links under the table of contents.

## Use it

Requires Hugo extended 0.158.0 or newer and Go (for Hugo modules).

```sh
cd site
hugo mod init github.com/you/your-site
```

`hugo.toml`:

```toml
theme = "github.com/openchack/hugo-docs-theme"

[module]
  [[module.imports]]
    path = "github.com/openchack/hugo-docs-theme"

[outputs]
  home    = ["HTML", "RSS", "MARKDOWN", "LLMS"]
  page    = ["HTML", "MARKDOWN"]
  section = ["HTML", "RSS", "MARKDOWN"]

[params]
  BookRepo = "https://github.com/you/your-repo"
  BookTheme = "light"

[params.DocsTheme]
  logo = "images/logo.svg"
```

Hugo does not merge `outputs` from a theme, so the site has to list the
`MARKDOWN` and `LLMS` formats itself, as above.

Brand spacing: the space between a logo and the name after it (the site's
`logo` and `wordmark`, or `partOf.logo` and its name) is a quarter of the
logo's height, so it scales with the logo.

Colours follow the [openchack brand](https://openchack.com/brand/): the
theme sets the shared neutrals, and each site sets its one accent as
`color-link` (see `colors` below).

## Parameters

All under `[params.DocsTheme]`; every one is optional.

| Parameter | Default | What it does |
|---|---|---|
| `defaultTheme` | `dark` | Theme a first-time visitor sees: `dark`, `light`, or `auto` (follow the OS setting). The toggle's saved choice wins after that. |
| `logo` | none (a text wordmark of the site title) | SVG under `assets/`, inlined into the top bar. |
| `wordmark` | none | The name as text, after the logo or on its own, as a list of parts: `["open", "chack"]`. The first part is in the text colour, the rest in `wordmarkAccent`. |
| `wordmarkAccent` | the link colour | Colour of the name's later parts on the light theme. |
| `wordmarkAccentDark` | `wordmarkAccent` | The same on the dark theme. |
| `colors` | the shared openchack neutrals ([brand](https://openchack.com/brand/)) | The site's own palette: tables `colors.light` and `colors.dark` mapping hugo-book's CSS variables (without `--`, such as `body-background`, `body-font-color`, `color-link`, `gray-100`) to values. The browser's theme colour follows `body-background`. |
| `logoThemeColor` | none | A colour in the SVG to replace with `currentColor`, so the logo follows the light/dark text colour. |
| `githubURL` | `params.BookRepo` | Where the GitHub icon in the top bar links. With neither set, there's no icon. |
| `partOf` | none | A wider project the site belongs to, as `{ name = "openchack", url = "https://openchack.com/" }`: shown as "part of openchack" beside the logo, after a divider; on narrow screens only `partOf.logo` shows. |
| `partOf.label` | `"part of"` | The words before the name, such as `"by"`. |
| `partOf.logo` | none | An SVG asset inlined before the name. The theme ships openchack's mark as `openchack/mark.svg`. |
| `partOf.wordmark` | none | The name in two colours, as `["open", "chack"]`: the first part in the text colour, the rest in `partOf.accent` (`partOf.accentDark` on the dark theme). |
| `storageKey` | `<site title>-doc-theme` | `localStorage` key for the light/dark choice. |
| `themeColor` | `#183D54` | `theme_color` in `manifest.json`. |
| `issueLabels` | none | Comma-separated labels for the "Report an issue" link. |
| `sourceDir` | none | Repo folder the content comes from, for "View page source" links (`<BookRepo>/blob/main/<sourceDir>/<file>`). Without it, only pages with a `sourcePath` front-matter value get the link. |
| `articleType` | `WebPage` | schema.org type of non-home pages, for example `TechArticle`. |
| `sameAs` | none | Extra profile URLs for the Organization in JSON-LD. |
| `software` | none | A table (`name`, `applicationCategory`, `operatingSystem`, `license`) that makes the site describe a SoftwareApplication instead of an Organization. |

Page front matter can set `sourcePath` (repo path of the file that produced a
generated page) to point "View page source" somewhere other than the content
file.

## Test

```sh
make test
```

builds [`test/site`](test/site/) against this checkout and checks the output
([`test/check.sh`](test/check.sh)). CI runs it on every push and pull request.

## Develop against a local copy

In the site's `go.mod`:

```
replace github.com/openchack/hugo-docs-theme => ../../hugo-docs-theme
```

Remove it before committing.

## Licence

Apache 2.0.
