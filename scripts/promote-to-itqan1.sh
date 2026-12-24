#!/usr/bin/env bash
set -euo pipefail

# Safely promotes tested code from Itqan 2 (/home/antigravity/itqan-2)
# to Itqan 1 (/home/antigravity/halaqah-app) ONLY when requested.
# Preserves Itqan 1's production identity, storage keys, GitHub DB (data/itqan-db.json), and live user data.

ITQAN2_DIR="/home/antigravity/itqan-2"
ITQAN1_DIR="/home/antigravity/halaqah-app"
DRY_RUN="${1:-}"

echo "==> 1. Verifying Itqan 2 syntax & unit tests..."
cd "$ITQAN2_DIR"
for f in js/*.js sw.js; do
  node --check "$f"
done
node --test tests/analytics.test.mjs

echo "==> 2. Syncing latest Itqan 1 (origin/main) to preserve live production database..."
cd "$ITQAN1_DIR"
git fetch origin main
git pull --rebase origin main

echo "==> 3. Copying code & assets from Itqan 2 -> Itqan 1 (preserving data/itqan-db.json & production config)..."
rsync -a --delete \
  --exclude '.git/' \
  --exclude '.github/' \
  --exclude 'data/itqan-db.json' \
  --exclude 'data/cloud-config.json' \
  --exclude 'js/app-config.js' \
  --exclude 'manifest.json' \
  --exclude 'scripts/promote-to-itqan1.sh' \
  "$ITQAN2_DIR/" "$ITQAN1_DIR/"

echo "==> 4. Writing Itqan 1 production identity (js/app-config.js, index.html, sw.js)..."
cat > "$ITQAN1_DIR/js/app-config.js" <<'EOF'
// Centralized project environment configuration (Itqan 1 — Production).

export const APP_CONFIG = Object.freeze({
  projectId: 'itqan1',
  isDevEdition: false,
  brandAr: 'إتقان',
  brandEn: 'Itqan',
  storageKey: 'itqan_halaqah_state_v1',
  dbName: 'itqan_halaqah_db',
  authKey: 'itqan_auth_session_v1',
  langKey: 'itqan_lang',
  themeKey: 'itqan_theme',
  cloudConfigKey: 'itqan_cloud_sync_cfg_v1',
  githubConfigKey: 'itqan_github_db_config_v1',
  defaultRoomId: 'itqan_main',
  repoOwner: 'calm999',
  repoName: 'itqan-halaqah',
  liveUrl: 'https://calm999.github.io/itqan-halaqah/',
  productionRepoOwner: 'calm999',
  productionRepoName: 'itqan-halaqah',
  productionLiveUrl: 'https://calm999.github.io/itqan-halaqah/',
});
EOF

# Convert Itqan 2 title/cache prefix and V2.XX version tags to Itqan 1 production naming (vXX)
sed -i -E 's/إتقان 2/إتقان/g; s/Itqan 2/Itqan/g; s/\[V2\.([0-9]+)\]/[v\1]/g; s/\?v=2\.([0-9]+)/?v=\1/g' "$ITQAN1_DIR/index.html"
sed -i -E "s/itqan2-halaqah-/itqan-halaqah-/g; s/V2\.([0-9]+)/v\1/g; s/\?v=2\.([0-9]+)/?v=\1/g" "$ITQAN1_DIR/sw.js"
sed -i -E "s/APP_VERSION = 'V2\.([0-9]+)'/APP_VERSION = 'v\1'/g; s/\?v=2\.([0-9]+)/?v=\1/g" "$ITQAN1_DIR"/js/*.js

echo "==> 5. Verifying Itqan 1 syntax & unit tests after promotion..."
cd "$ITQAN1_DIR"
for f in js/*.js sw.js; do
  node --check "$f"
done
node --test tests/analytics.test.mjs

if [ "$DRY_RUN" = "--dry-run" ]; then
  echo "==> DRY RUN complete. Review changes in $ITQAN1_DIR with git status / git diff."
  git status -s
  exit 0
fi

if [ -z "$(git status --porcelain)" ]; then
  echo "==> Itqan 1 is already up to date with Itqan 2."
  exit 0
fi

APP_VER=$(grep -oE "APP_VERSION = '[Vv][0-9]+(\.[0-9]+)?'" "$ITQAN1_DIR/js/app.js" | head -n 1 | cut -d"'" -f2)
git add -A
git commit -m "chore(promote): update Itqan 1 from Itqan 2 ([${APP_VER:-latest}])"
git pull --rebase origin main
git push origin main

echo "==> SUCCESS: Itqan 1 updated and pushed to https://github.com/calm999/itqan-halaqah !"
