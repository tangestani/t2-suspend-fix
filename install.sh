#!/usr/bin/env bash
set -euo pipefail

SERVICE_NAME="t2-suspend-fix.service"
SCRIPT_NAME="t2-suspend-fix"
INSTALL_SCRIPT="/usr/local/sbin/${SCRIPT_NAME}"
INSTALL_SERVICE="/etc/systemd/system/${SERVICE_NAME}"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ ${EUID} -ne 0 ]]; then
  exec sudo bash "$0" "$@"
fi

if [[ ! -f "${SCRIPT_DIR}/${SCRIPT_NAME}" ]]; then
  echo "Missing ${SCRIPT_DIR}/${SCRIPT_NAME}" >&2
  exit 1
fi

if [[ ! -f "${SCRIPT_DIR}/${SERVICE_NAME}" ]]; then
  echo "Missing ${SCRIPT_DIR}/${SERVICE_NAME}" >&2
  exit 1
fi

bash -n "${SCRIPT_DIR}/${SCRIPT_NAME}"

backup_dir="/var/backups/t2-suspend-fix/$(date +%Y%m%d-%H%M%S)"
made_backup=0
mkdir -p "$backup_dir"

backup_if_exists() {
  local path="$1"
  local name="$2"
  if [[ -e "$path" ]]; then
    cp -a "$path" "$backup_dir/$name"
    made_backup=1
  fi
}

backup_if_exists "$INSTALL_SCRIPT" "$SCRIPT_NAME"
backup_if_exists "$INSTALL_SERVICE" "$SERVICE_NAME"

if [[ $made_backup -eq 0 ]]; then
  rmdir "$backup_dir"
else
  echo "Backed up previous install to: $backup_dir"
fi

install -Dm0755 "${SCRIPT_DIR}/${SCRIPT_NAME}" "$INSTALL_SCRIPT"
install -Dm0644 "${SCRIPT_DIR}/${SERVICE_NAME}" "$INSTALL_SERVICE"

systemctl daemon-reload
systemctl enable "$SERVICE_NAME"
systemctl reset-failed "$SERVICE_NAME" >/dev/null 2>&1 || true

echo "Installed $SCRIPT_NAME to $INSTALL_SCRIPT"
echo "Installed $SERVICE_NAME to $INSTALL_SERVICE"
echo "Enabled $SERVICE_NAME. It will run automatically around suspend/resume."
echo "Note: not starting it now, because ExecStart is the pre-suspend path."
