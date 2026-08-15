#!/usr/bin/env bash
#
# dsh-profile-web-pack — one-command deploy of your full DSH web plugin set.
#
# What it does:
#   1. Ensures pnpm is installed.
#   2. Places this pack's package.json, pnpm-workspace.yaml and cordis.patch.yml
#      into the target DSH profile directory (backing up an existing one).
#   3. Installs all plugins and reconciles dsh.profile.bundles.
#   4. Tells you the boot command.
#
# Usage:
#   ./setup.sh                        # deploy to the default 'web' profile
#   DSH_PROFILE=myprod ./setup.sh     # deploy to a differently-named profile
#   DSH_HOME=/path/to/dsh ./setup.sh  # use a non-default DSH home
#
set -euo pipefail

# --- 0. Resolve DSH_HOME and profile name -------------------------------
DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
PROFILE_NAME="${DSH_PROFILE:-web}"
PROFILE_DIR="$DSH_HOME/profiles/$PROFILE_NAME"
PACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> DSH home : $DSH_HOME"
echo "==> Profile  : $PROFILE_NAME  ($PROFILE_DIR)"

# --- 1. Ensure pnpm ------------------------------------------------------
if ! command -v pnpm >/dev/null 2>&1; then
  echo "==> pnpm not found. Installing via corepack/npm..."
  (corepack enable && corepack prepare pnpm@latest --activate) 2>/dev/null \
    || npm install -g pnpm
fi
echo "==> pnpm: $(pnpm --version)"

# --- 2. Ensure the profile directory exists (dsh CLI would, but we pre-seed) --
mkdir -p "$PROFILE_DIR"

# Back up any existing profile so a re-run never destroys prior state.
if [[ -f "$PROFILE_DIR/package.json" || -f "$PROFILE_DIR/cordis.yml" ]]; then
  BACKUP="$PROFILE_DIR.bak-$(date +%Y%m%d-%H%M%S)"
  echo "==> Existing profile detected -> backing up to $BACKUP"
  cp -a "$PROFILE_DIR" "$BACKUP"
fi

# --- 3. Install the pack files -------------------------------------------
echo "==> Writing pack manifest into profile..."
cp "$PACK_DIR/package.json"        "$PROFILE_DIR/package.json"
cp "$PACK_DIR/pnpm-workspace.yaml" "$PROFILE_DIR/pnpm-workspace.yaml"
cp "$PACK_DIR/cordis.yml"          "$PROFILE_DIR/cordis.yml"
if [[ ! -f "$PROFILE_DIR/cordis.patch.yml" ]]; then
  cp "$PACK_DIR/cordis.patch.yml"  "$PROFILE_DIR/cordis.patch.yml"
fi

# --- 4. Install plugins & reconcile bundles ------------------------------
# Prefer the real `dsh` CLI when on PATH; otherwise bootstrap via npx.
run_dsh_plugin() {
  if command -v dsh >/dev/null 2>&1; then
    dsh plugin --profile "$PROFILE_NAME" install
  elif command -v npx >/dev/null 2>&1; then
    npx --yes -p @deepseek-ai/dsh dsh plugin --profile "$PROFILE_NAME" install
  else
    echo "!! Neither 'dsh' on PATH nor 'npx' available." >&2
    echo "   Install @deepseek-ai/dsh (or Node.js with npx) and re-run." >&2
    exit 1
  fi
}

echo "==> Installing plugins + reconciling bundle layers..."
run_dsh_plugin

echo
echo "✅ Done. Your web plugin pack is installed into profile '$PROFILE_NAME'."
echo
echo "   Boot the web app:"
echo "     dsh web            # or: dsh --profile $PROFILE_NAME"
echo
echo "   Verify the composed config tree:"
echo "     dsh --profile $PROFILE_NAME --dump-config"
