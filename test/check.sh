#!/bin/sh
# Builds test/site against this checkout of the theme and checks the output.
# Run from anywhere: make test.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
fail=0

build() { # build <name> [VAR=value...] [hugo flags...]: build into $out/<name>
  name=$1; shift
  vars=""
  while [ $# -gt 0 ] && case $1 in *=*) true;; *) false;; esac; do vars="$vars $1"; shift; done
  # shellcheck disable=SC2086
  env $vars hugo --quiet --source "$here/site" --destination "$out/$name" "$@"
}

expect() { # expect <file> [--] <grep -E pattern> <what it means>
  f=$1; shift; [ "$1" = -- ] && shift
  if grep -Eq -e "$1" "$f"; then echo "ok   $2"; else echo "FAIL $2"; fail=1; fi
}
reject() { # reject <file> <grep -E pattern> <what it means>
  if grep -Eq "$2" "$1"; then echo "FAIL $3"; fail=1; else echo "ok   $3"; fi
}

build default
expect "$out/default/index.html" '<html[^>]* data-theme="?dark' "dark is the default theme"

build light HUGO_PARAMS_DOCSTHEME_DEFAULTTHEME=light
expect "$out/light/index.html" '<html[^>]* data-theme="?light' "defaultTheme = \"light\" starts light"

build auto HUGO_PARAMS_DOCSTHEME_DEFAULTTHEME=auto
reject "$out/auto/index.html" '<html[^>]* data-theme=' "defaultTheme = \"auto\" leaves the choice to the OS"
expect "$out/auto/index.html" 'matchMedia\("\(prefers-color-scheme: dark\)"\)' "auto mode reads the OS setting"

expect "$out/default/index.html" 'class="top-nav-brand top-nav-wordmark"[^>]*>Example</a>' "no logo: the site title as a text wordmark"

build wordmark --config "$here/site/hugo.toml,$here/site/wordmark.toml"
expect "$out/wordmark/index.html" '<a class="top-nav-brand"[^>]*>[[:space:]]*<svg' "logo is inlined"
expect "$out/wordmark/index.html" '<span class="top-nav-name">open<span class="top-nav-name-accent">chack</span></span>' "two-part name after the logo"
expect "$out/wordmark/index.html" -- '--wordmark-accent:#8A5C2E;--wordmark-accent-dark:#D8A866' "accent colours passed to the CSS"
reject "$out/wordmark/index.html" '<a class="top-nav-brand"[^>]*aria-label=' "no aria-label when the name is visible text"
reject "$out/default/index.html" 'top-nav-name' "no name span without params.DocsTheme.wordmark"

expect "$out/default/index.html" '<a class="top-nav-github" href="https://github.com/openchack/hugo-docs-theme"[^>]*aria-label="GitHub"' "GitHub link in the top bar, from BookRepo"
reject "$out/default/index.html" 'top-nav-org' "no part-of link without params.DocsTheme.partOf"

build partof --config "$here/site/hugo.toml,$here/site/partof.toml"
expect "$out/partof/index.html" '<a class="top-nav-github" href="https://github.com/openchack"' "githubURL overrides BookRepo for the GitHub link"
expect "$out/partof/index.html" '<a class="top-nav-org" href="https://openchack.com/"[^>]*>[^<]*<span>openchack</span>' "part-of link names and links the wider project"

build colors --config "$here/site/hugo.toml,$here/site/colors.toml"
expect "$out/colors/index.html" 'html\[data-theme="?light"?\][[:space:]]*\{[^}]*--body-background:[[:space:]]*#fbf7f1' "light palette from params.DocsTheme.colors.light"
expect "$out/colors/index.html" 'html\[data-theme="?dark"?\][[:space:]]*\{[^}]*--color-link:[[:space:]]*#e3a95c' "dark palette from params.DocsTheme.colors.dark"
expect "$out/colors/index.html" 'CHROME = \{ light: "#fbf7f1", dark: "#1b140e" \}' "browser theme-color follows the palette"
reject "$out/default/index.html" 'html\[data-theme="?light"?\][[:space:]]*\{[^}]*--body-background' "no palette override without params.DocsTheme.colors"

css=$(ls "$out"/default/book*.css)
expect "$css" '--body-font-color: ?#13263f' "shared neutrals: Ink text on light"
expect "$css" '--body-background: ?#0b1a2e' "shared neutrals: Night background on dark"
expect "$css" '--color-visited-link: ?var\(--color-link\)' "visited links keep the brand's link colour"
reject "$css" '#4fc3ff|#a99bff|#d4e2f2' "no off-palette colours left in the theme"

expect "$out/default/index.html" '<pre tabindex="0" class="chroma"' "code blocks use the palette's highlighting classes"
reject "$out/default/index.html" '#272822' "no inline Monokai colours"
expect "$css" '\.chroma \.c1? ?\{|\.chroma \.c,|\.chroma \.c1,' "highlighting colours ship in the theme's CSS"

if build bad HUGO_PARAMS_DOCSTHEME_DEFAULTTHEME=purple 2>/dev/null; then
  echo "FAIL an unknown defaultTheme fails the build"; fail=1
else
  echo "ok   an unknown defaultTheme fails the build"
fi

expect "$out/default/index.md" 'Some text\.' "Markdown copy of each page"
expect "$out/default/llms.txt" 'Example' "llms.txt"
expect "$out/default/robots.txt" 'Sitemap: https://example.org/sitemap.xml' "robots.txt points at the sitemap"

exit $fail
