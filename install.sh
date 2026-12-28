#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. config/ 配下を ~/.config/ へ実体コピー（既存があれば退避）
mkdir -p "$HOME/.config"
for src in "$REPO_DIR"/config/*; do
  [ -e "$src" ] || continue
  dst="$HOME/.config/$(basename "$src")"
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "${dst}.bak.$(date +%s)"
  fi
  cp -r "$src" "$dst"
done

# 2. .bashrc を実体コピー
if [ -e "$HOME/.bashrc" ] || [ -L "$HOME/.bashrc" ]; then
  mv "$HOME/.bashrc" "$HOME/.bashrc.bak.$(date +%s)"
fi
cp "$REPO_DIR/os/linux/.bashrc" "$HOME/.bashrc"

# 3. mise の導入とツール群の一括復元
if ! command -v mise >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/mise" ]; then
  curl -fsSL https://mise.run | sh
fi
MISE_BIN="$(command -v mise 2>/dev/null || echo "$HOME/.local/bin/mise")"
"$MISE_BIN" install

echo "セットアップ完了！ 'source ~/.bashrc' を実行して反映してね"
