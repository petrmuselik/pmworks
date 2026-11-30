#!/bin/bash
# Build and deploy the secondary site + update feed to Cloudflare (https://desco.pmworkshop.workers.dev).
# Needs a Cloudflare login (`npx wrangler login`) or CLOUDFLARE_API_TOKEN + CLOUDFLARE_ACCOUNT_ID.
# PUBLISHES publicly — run only when the content is meant to be public.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
REQUIRE_FEED="${REQUIRE_FEED:-1}" ./scripts/build-cf-dist.sh
if [[ "${1:-}" == "--dry-run" ]]; then npx wrangler deploy --dry-run; else npx wrangler deploy; fi
