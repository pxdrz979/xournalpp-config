#!/usr/bin/env bash
set -euo pipefail

if pgrep -x xournalpp >/dev/null 2>&1; then
  echo "Aviso: feche o Xournal++ antes de rodar ./install.sh para evitar sobrescrever settings.xml."
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/xournalpp"

if [ -d "$TARGET_DIR" ]; then
  BACKUP_DIR="${TARGET_DIR}.backup-$(date +%Y%m%d-%H%M%S)"
  cp -r "$TARGET_DIR" "$BACKUP_DIR"
  echo "Backup salvo em: $BACKUP_DIR"
fi

mkdir -p "$TARGET_DIR/palettes" "$TARGET_DIR/plugins/FitWidthCenter"

cp "$REPO_DIR/config/toolbar.ini" "$TARGET_DIR/toolbar.ini"
cp "$REPO_DIR/config/palettes/samsung-tab-s10-dark.gpl" "$TARGET_DIR/palettes/samsung-tab-s10-dark.gpl"
cp "$REPO_DIR/config/plugins/FitWidthCenter/"* "$TARGET_DIR/plugins/FitWidthCenter/"

sed "s|{{XOURNALPP_DIR}}|$TARGET_DIR|g; s|\\\\|/|g" "$REPO_DIR/config/settings.xml" > "$TARGET_DIR/settings.xml"

echo "Configuracao do Xournal++ aplicada em: $TARGET_DIR"
