#!/bin/bash
# Assemble the folder Cloudflare serves: the public site files + the update feed (updates/).
# Every deploy REPLACES the whole site, so updates/ (appcast.xml + the current DMG) must always be
# present here when deploying — otherwise installed Desco copies would lose their update feed.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
OUT=".cf-dist"
rm -rf "$OUT"; mkdir -p "$OUT"
# Site: HTML, CSS, images, media, sub-pages and the example MDM profile. Not git data, scripts or configs.
rsync -a --exclude='.git' --exclude='.gitignore' --exclude='scripts' --exclude='.cf-dist' --exclude='node_modules' \
      --exclude='wrangler.jsonc' --exclude='README.md' --exclude='.DS_Store' --exclude='updates' ./ "$OUT/"
# Update feed + DMG(s).
mkdir -p "$OUT/updates"
if compgen -G "updates/*" > /dev/null; then cp -R updates/. "$OUT/updates/"; fi
rm -f "$OUT/updates/.keep"
# Safety: a missing feed would silently strand installed apps.
if [[ "${REQUIRE_FEED:-0}" == "1" && ! -f "$OUT/updates/appcast.xml" ]]; then
  echo "✗ updates/appcast.xml is missing — refusing to build a site without the update feed." >&2; exit 1
fi
# Cloudflare asset limit: 25 MiB per file.
big=$(find "$OUT" -type f -size +25000k | head -3)
if [[ -n "$big" ]]; then echo "✗ files over the 25 MiB limit:"; echo "$big"; exit 1; fi
echo "▸ built $OUT: $(find "$OUT" -type f | wc -l | tr -d ' ') files, $(du -sh "$OUT" | cut -f1)"
