#!/usr/bin/env bash
#
# deploy.sh — validate that the site builds production-ready, then deploy it.
#
# The build must pass EVERY check below before `netlify deploy` is invoked.
# Any failure exits non-zero and nothing is published.
#
#   ./deploy.sh              build, validate, deploy to production
#   ./deploy.sh --dry-run    build and validate only, never deploy
#   ./deploy.sh --draft      deploy a Netlify draft (preview URL, not production)
#
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

PUBLISH_DIR="public"
DRY_RUN=0
DEPLOY_PROD=1

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --draft)   DEPLOY_PROD=0 ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

step() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
ok()   { printf '    \033[32m✓\033[0m %s\n' "$1"; }
die()  { printf '    \033[31m✗ %s\033[0m\n' "$1" >&2; exit 1; }

# ---------------------------------------------------------------------------
# 1. Preflight
# ---------------------------------------------------------------------------
step "Preflight"

command -v hugo >/dev/null 2>&1 || die "hugo is not installed"
ok "hugo present — $(hugo version | head -1)"

# The theme is a git submodule; an empty dir here silently produces a site with
# no layouts (hugo still exits 0). Catch it before wasting a build.
if [ -z "$(ls -A themes/terminal 2>/dev/null)" ]; then
  die "themes/terminal is empty — run: git submodule update --init --recursive"
fi
ok "theme submodule populated"

# Guard against the resources/_gen cache being used to store real source files.
# `hugo --gc` purges that directory, so anything parked there gets deleted.
if [ -d resources/_gen/images ]; then
  stray=$(find resources/_gen/images -maxdepth 1 -type f ! -name '*_hu_*' 2>/dev/null | wc -l | tr -d ' ')
  if [ "$stray" -gt 0 ]; then
    die "$stray non-cache file(s) in resources/_gen/images — that is Hugo's cache and --gc will delete them. Move source images into content/ or assets/ first."
  fi
fi
ok "no source files parked in Hugo's cache"

# ---------------------------------------------------------------------------
# 2. Clean production build
# ---------------------------------------------------------------------------
step "Building (clean, production)"

rm -rf "$PUBLISH_DIR"

BUILD_LOG=$(mktemp)
trap 'rm -f "$BUILD_LOG"' EXIT

if ! HUGO_ENV=production hugo --gc --minify > "$BUILD_LOG" 2>&1; then
  cat "$BUILD_LOG" >&2
  die "hugo exited non-zero"
fi
ok "hugo exited 0"

# ---------------------------------------------------------------------------
# 3. Validate the build is production-ready
# ---------------------------------------------------------------------------
step "Validating output"

# Hugo can exit 0 while still logging errors.
if grep -q '^ERROR' "$BUILD_LOG"; then
  grep '^ERROR' "$BUILD_LOG" >&2
  die "build logged ERROR lines"
fi
ok "no ERROR lines in build log"

# The classic broken-theme symptom: exits 0, renders nothing usable.
if grep -q 'found no layout file' "$BUILD_LOG"; then
  grep 'found no layout file' "$BUILD_LOG" >&2
  die "missing layouts — the site would deploy unstyled/empty"
fi
ok "every page kind has a layout"

[ -s "$PUBLISH_DIR/index.html" ] || die "$PUBLISH_DIR/index.html missing or empty"
ok "homepage rendered"

# Routes that must exist for this site to be considered complete.
for route in about/index.html posts/index.html photos/index.html 404.html; do
  [ -s "$PUBLISH_DIR/$route" ] || die "expected route missing: /$route"
done
ok "required routes present (about, posts, photos, 404)"

# At least one real post must have been published.
post_count=$(find "$PUBLISH_DIR/posts" -mindepth 2 -name index.html -not -path "*/page/*" 2>/dev/null | wc -l | tr -d ' ')
[ "$post_count" -ge 1 ] || die "no published posts found under /posts"
ok "$post_count post page(s) published"

# Gallery images must have actually been processed.
photo_count=$(find "$PUBLISH_DIR/photos" -name '*.jpg' 2>/dev/null | wc -l | tr -d ' ')
[ "$photo_count" -ge 1 ] || die "no processed images under /photos"
ok "$photo_count gallery image file(s) generated"

# Drafts must never reach production.
if grep -rlq 'draft: true' "$PUBLISH_DIR" 2>/dev/null; then
  die "draft content leaked into $PUBLISH_DIR"
fi
ok "no draft content in output"

printf '\n    build size: %s\n' "$(du -sh "$PUBLISH_DIR" | cut -f1)"

# ---------------------------------------------------------------------------
# 4. Deploy
# ---------------------------------------------------------------------------
if [ "$DRY_RUN" -eq 1 ]; then
  step "Dry run — validation passed, skipping deploy"
  exit 0
fi

step "Deploying to Netlify"

command -v netlify >/dev/null 2>&1 || die "netlify CLI not installed — npm i -g netlify-cli"

if [ "$DEPLOY_PROD" -eq 1 ]; then
  netlify deploy --prod --dir="$PUBLISH_DIR"
else
  netlify deploy --dir="$PUBLISH_DIR"
fi
