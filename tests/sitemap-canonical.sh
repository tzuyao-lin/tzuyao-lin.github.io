#!/usr/bin/env bash
# Checks that every URL in the rendered sitemap.xml is the canonical URL its
# page declares, so Search Console sees no "Alternate page with proper
# canonical tag" entries.
#
# Run after `quarto render`; SITE_DIR defaults to docs/.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
site="$(cd "${SITE_DIR:-$repo_root/docs}" && pwd)"
site_url="$(sed -nE 's/^[[:space:]]*site-url:[[:space:]]*(.*[^[:space:]])[[:space:]]*$/\1/p' "$repo_root/_quarto.yml")"

fail() {
  echo "FAIL: $1"
  exit 1
}

[[ -n "$site_url" ]] || fail "site-url not found in _quarto.yml"
[[ -f "$site/sitemap.xml" ]] || fail "$site/sitemap.xml missing; run quarto render first"

count=0
while IFS= read -r url; do
  path="${url#"$site_url"}"
  file="$site$path"
  [[ "$file" == */ ]] && file="${file}index.html"
  [[ -f "$file" ]] || fail "sitemap URL $url has no rendered file ($file)"

  canonical="$(grep -oE '<link rel="canonical" href="[^"]*"' "$file" | sed -E 's/.*href="([^"]*)"/\1/' | head -n1)"
  [[ "$canonical" == "$url" ]] ||
    fail "sitemap lists $url but the page's canonical is '${canonical:-<none>}'"
  count=$((count + 1))
done < <(sed -nE 's#.*<loc>([^<]*)</loc>.*#\1#p' "$site/sitemap.xml")

[[ "$count" -gt 0 ]] || fail "sitemap.xml has no URLs"
echo "PASS: $count sitemap URLs match their canonical URLs"
