#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DEST="${HOME}/.local/bin"
SYSTEMD_DEST="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/scriptguard"

mkdir -p "$BIN_DEST" "$SYSTEMD_DEST" "$STATE_DIR" "$HOME/scripts"

install -m 755 "${REPO_DIR}/bin/sguard" "${BIN_DEST}/sguard"
install -m 755 "${REPO_DIR}/bin/sguard-flip" "${BIN_DEST}/sguard-flip"
install -m 755 "${REPO_DIR}/bin/sguard-list" "${BIN_DEST}/sguard-list"
install -m 755 "${REPO_DIR}/bin/scriptguard-watch.sh" "${BIN_DEST}/scriptguard-watch.sh"
install -m 644 "${REPO_DIR}/systemd/scriptguard-watch.service" "${SYSTEMD_DEST}/scriptguard-watch.service"

touch "${STATE_DIR}/registry.tsv" "${STATE_DIR}/untested_runs.log"

echo "Installed ScriptGuard binaries to ${BIN_DEST}"
echo "Installed systemd service to ${SYSTEMD_DEST}/scriptguard-watch.service"
echo ""
echo "To enable the watcher:"
echo "  systemctl --user daemon-reload"
echo "  systemctl --user enable --now scriptguard-watch.service"
