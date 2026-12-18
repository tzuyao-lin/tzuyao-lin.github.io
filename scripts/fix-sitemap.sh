#!/usr/bin/env bash
# Quarto post-render hook: make sitemap.xml list the canonical URL of each page.
#
# Quarto writes `/index.html` for the home page and for every post, but the
# pages declare `/` and `/posts/<slug>/` as their canonical URL. Search
# Console reports the `index.html` entries as "Alternate page with proper
# canonical tag", so point the sitemap at the canonical form instead.

set -euo pipefail

sitemap="${QUARTO_PROJECT_OUTPUT_DIR:-docs}/sitemap.xml"
[[ -f "$sitemap" ]] || { echo "fix-sitemap: $sitemap not found" >&2; exit 1; }

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
sed -E 's#(<loc>[^<]*/)index\.html</loc>#\1</loc>#' "$sitemap" >"$tmp"
cat "$tmp" >"$sitemap"
