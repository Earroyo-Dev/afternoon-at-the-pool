#!/usr/bin/env bash
# Installs or uninstalls Afternoon at the Pool as a per-user Ubuntu desktop
# application without requiring root access.

set -euo pipefail

APP_ID="afternoon-at-the-pool"
APP_NAME="Afternoon at the Pool"
APP_COMMENT="Find the owner of something lost at the bottom of the pool."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
INSTALL_DIR="${DATA_HOME}/${APP_ID}"
INSTALLED_BIN="${INSTALL_DIR}/${APP_ID}"
APPLICATIONS_DIR="${DATA_HOME}/applications"
DESKTOP_FILE="${APPLICATIONS_DIR}/${APP_ID}.desktop"
HICOLOR_DIR="${DATA_HOME}/icons/hicolor"
ICON_DIR="${HICOLOR_DIR}/512x512/apps"
INSTALLED_ICON="${ICON_DIR}/${APP_ID}.png"

EXPORT_BIN="${REPO_ROOT}/build/linux/${APP_ID}.x86_64"
BUNDLED_BIN="${REPO_ROOT}/${APP_ID}.x86_64"
SOURCE_ICON="${REPO_ROOT}/assets/branding/${APP_ID}.png"

usage() {
	cat <<EOF
Usage: $(basename "$0") [install | --uninstall | --help]

Installs Afternoon at the Pool into the current Ubuntu user's applications menu
under \${XDG_DATA_HOME:-\$HOME/.local/share} (no sudo required).

Commands:
  install       Export (if needed) and install the binary, icon, and .desktop entry (default).
  --uninstall   Remove the installed binary, icon, and .desktop entry (keeps user://settings.cfg).
  -h, --help    Show this help message.
EOF
}

refresh_desktop_caches() {
	if [[ -d "${APPLICATIONS_DIR}" ]] && command -v update-desktop-database >/dev/null 2>&1; then
		update-desktop-database -q "${APPLICATIONS_DIR}" || true
	fi
	if [[ -d "${HICOLOR_DIR}" ]]; then
		touch "${HICOLOR_DIR}" || true
		if [[ -f "${HICOLOR_DIR}/index.theme" ]] && command -v gtk-update-icon-cache >/dev/null 2>&1; then
			gtk-update-icon-cache -q -f -t "${HICOLOR_DIR}" || true
		fi
	fi
}

find_or_export_binary() {
	if [[ -x "${EXPORT_BIN}" ]]; then
		printf '%s\n' "${EXPORT_BIN}"
		return 0
	fi
	if [[ -x "${BUNDLED_BIN}" ]]; then
		printf '%s\n' "${BUNDLED_BIN}"
		return 0
	fi

	if ! command -v godot >/dev/null 2>&1; then
		echo "Error: No exported Linux binary found and 'godot' is not on PATH." >&2
		echo "Install Godot 4.7.2 standard edition or run from a prebuilt release archive." >&2
		exit 1
	fi

	local user_template="${HOME}/.local/share/godot/export_templates/4.7.2.stable/linux_release.x86_64"
	local system_template="/usr/share/godot/export_templates/4.7.2.stable/linux_release.x86_64"
	if [[ ! -f "${user_template}" && ! -f "${system_template}" ]]; then
		echo "Error: Godot 4.7.2 Linux export templates are not installed." >&2
		echo "Install them in Godot via Editor -> Manage Export Templates..., or extract" >&2
		echo "Godot_v4.7.2-stable_export_templates.tpz into:" >&2
		echo "  ${HOME}/.local/share/godot/export_templates/4.7.2.stable/" >&2
		exit 1
	fi

	echo "Exporting standalone Linux build to ${EXPORT_BIN}..." >&2
	mkdir -p "$(dirname "${EXPORT_BIN}")"
	godot --headless --path "${REPO_ROOT}" --import >&2
	godot --headless --path "${REPO_ROOT}" --export-release "Linux" "${EXPORT_BIN}" >&2
	chmod 755 "${EXPORT_BIN}"
	printf '%s\n' "${EXPORT_BIN}"
}

escape_desktop_exec_arg() {
	local value="$1"
	value="${value//\\/\\\\}"
	value="${value//\"/\\\"}"
	value="${value//\$/\\\$}"
	value="${value//\`/\\\`}"
	printf '"%s"' "${value}"
}

do_install() {
	if [[ ! -f "${SOURCE_ICON}" ]]; then
		echo "Error: Missing application icon at ${SOURCE_ICON}." >&2
		exit 1
	fi

	local source_bin
	source_bin="$(find_or_export_binary)"

	mkdir -p "${INSTALL_DIR}" "${APPLICATIONS_DIR}" "${ICON_DIR}"
	install -m 755 "${source_bin}" "${INSTALLED_BIN}"
	install -m 644 "${SOURCE_ICON}" "${INSTALLED_ICON}"

	local quoted_exec
	quoted_exec="$(escape_desktop_exec_arg "${INSTALLED_BIN}")"

	cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=${APP_NAME}
Comment=${APP_COMMENT}
Exec=${quoted_exec}
Icon=${APP_ID}
Terminal=false
Categories=Game;AdventureGame;
Keywords=pool;swimming;exploration;bracelet;
StartupNotify=true
StartupWMClass=${APP_NAME}
EOF
	chmod 644 "${DESKTOP_FILE}"

	if command -v desktop-file-validate >/dev/null 2>&1; then
		desktop-file-validate "${DESKTOP_FILE}"
	fi

	refresh_desktop_caches
	echo "Installed ${APP_NAME} for user '${USER:-$(id -un)}':"
	echo "  Executable:    ${INSTALLED_BIN}"
	echo "  Icon:          ${INSTALLED_ICON}"
	echo "  Desktop entry: ${DESKTOP_FILE}"
}

do_uninstall() {
	rm -f "${DESKTOP_FILE}" "${INSTALLED_ICON}" "${INSTALLED_BIN}"
	if [[ -d "${INSTALL_DIR}" ]]; then
		rmdir --ignore-fail-on-non-empty "${INSTALL_DIR}"
	fi
	refresh_desktop_caches
	echo "Uninstalled ${APP_NAME} desktop launcher from ${DATA_HOME}."
}

ACTION="${1:-install}"
if [[ $# -gt 1 ]]; then
	usage >&2
	exit 1
fi

case "${ACTION}" in
	install)
		do_install
		;;
	--uninstall|uninstall)
		do_uninstall
		;;
	-h|--help|help)
		usage
		;;
	*)
		echo "Error: Unknown argument '${ACTION}'." >&2
		usage >&2
		exit 1
		;;
esac
