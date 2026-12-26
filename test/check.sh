#!/bin/sh
# Builds test/site against this checkout of the theme and checks the output.
# Run from anywhere: make test.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
fail=0

build() { # build <name> [VAR=value...]: build the site into $out/<name>
  name=$1; shift
  env "$@" hugo --quiet --source "$here/site" --destination "$out/$name"
}

expect() { # expect <file> <grep -E pattern> <what it means>
  if grep -Eq "$2" "$1"; then echo "ok   $3"; else echo "FAIL $3"; fail=1; fi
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

if build bad HUGO_PARAMS_DOCSTHEME_DEFAULTTHEME=purple 2>/dev/null; then
  echo "FAIL an unknown defaultTheme fails the build"; fail=1
else
  echo "ok   an unknown defaultTheme fails the build"
fi

expect "$out/default/index.md" 'Some text\.' "Markdown copy of each page"
expect "$out/default/llms.txt" 'Example' "llms.txt"
expect "$out/default/robots.txt" 'Sitemap: https://example.org/sitemap.xml' "robots.txt points at the sitemap"

exit $fail
