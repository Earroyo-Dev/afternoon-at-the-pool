#!/usr/bin/env bash
# Builds a self-contained Ubuntu/Debian amd64 .deb package for Afternoon at the Pool.
# Usage: ./tools/build-deb.sh <version> [output-dir]

set -euo pipefail

APP_ID="afternoon-at-the-pool"
APP_NAME="Afternoon at the Pool"
APP_COMMENT="Find the owner of something lost at the bottom of the pool."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [[ $# -lt 1 || $# -gt 2 ]]; then
	echo "Usage: $(basename "$0") <version> [output-dir]" >&2
	echo "Example: $(basename "$0") 0.5.0 build/dist" >&2
	exit 1
fi

VERSION="${1#v}"
OUT_DIR="${2:-${REPO_ROOT}/build/dist}"
EXPORT_BIN="${REPO_ROOT}/build/linux/${APP_ID}.x86_64"
SOURCE_ICON="${REPO_ROOT}/assets/branding/${APP_ID}.png"

if ! command -v dpkg-deb >/dev/null 2>&1; then
	echo "Error: 'dpkg-deb' is required to build a .deb package." >&2
	exit 1
fi

if [[ ! -x "${EXPORT_BIN}" ]]; then
	echo "Error: Missing exported Linux binary at ${EXPORT_BIN}." >&2
	echo "Export it first (for example via ./tools/install-desktop.sh)." >&2
	exit 1
fi

if [[ ! -f "${SOURCE_ICON}" ]]; then
	echo "Error: Missing application icon at ${SOURCE_ICON}." >&2
	exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

PKG_ROOT="${WORK_DIR}/${APP_ID}_${VERSION}_amd64"
mkdir -p \
	"${PKG_ROOT}/DEBIAN" \
	"${PKG_ROOT}/opt/${APP_ID}" \
	"${PKG_ROOT}/usr/bin" \
	"${PKG_ROOT}/usr/share/applications" \
	"${PKG_ROOT}/usr/share/icons/hicolor/512x512/apps" \
	"${PKG_ROOT}/usr/share/doc/${APP_ID}"

install -m 755 "${EXPORT_BIN}" "${PKG_ROOT}/opt/${APP_ID}/${APP_ID}"
ln -s "/opt/${APP_ID}/${APP_ID}" "${PKG_ROOT}/usr/bin/${APP_ID}"
install -m 644 "${SOURCE_ICON}" "${PKG_ROOT}/usr/share/icons/hicolor/512x512/apps/${APP_ID}.png"

for doc in README.md CREDITS.md LICENSE LICENSE-ASSETS.md; do
	if [[ -f "${REPO_ROOT}/${doc}" ]]; then
		install -m 644 "${REPO_ROOT}/${doc}" "${PKG_ROOT}/usr/share/doc/${APP_ID}/${doc}"
	fi
done

DESKTOP_FILE="${PKG_ROOT}/usr/share/applications/${APP_ID}.desktop"
cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=${APP_NAME}
Comment=${APP_COMMENT}
Exec=/usr/bin/${APP_ID}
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

INSTALLED_SIZE="$(du -sk "${PKG_ROOT}" | cut -f1)"

cat > "${PKG_ROOT}/DEBIAN/control" <<EOF
Package: ${APP_ID}
Version: ${VERSION}
Section: games
Priority: optional
Architecture: amd64
Installed-Size: ${INSTALLED_SIZE}
Depends: libc6, libstdc++6, libvulkan1 | libgl1
Maintainer: Emmanuel Arroyo <emmanuel@afternoon-at-the-pool.local>
Homepage: https://github.com/Emmanuel-man/afternoon-at-the-pool
Description: Cozy third-person pool exploration game for Ubuntu
 Dive into a sunlit backyard pool, spot glinting lost treasures on the pool
 floor, and return them to the swimmers waiting around the deck.
EOF

cat > "${PKG_ROOT}/DEBIAN/postinst" <<'EOF'
#!/usr/bin/env bash
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
	update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
	gtk-update-icon-cache -q -f -t /usr/share/icons/hicolor || true
fi
EOF
chmod 755 "${PKG_ROOT}/DEBIAN/postinst"

cat > "${PKG_ROOT}/DEBIAN/postrm" <<'EOF'
#!/usr/bin/env bash
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
	update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
	gtk-update-icon-cache -q -f -t /usr/share/icons/hicolor || true
fi
EOF
chmod 755 "${PKG_ROOT}/DEBIAN/postrm"

mkdir -p "${OUT_DIR}"
DEB_PATH="${OUT_DIR}/${APP_ID}_${VERSION}_amd64.deb"
dpkg-deb --root-owner-group --build "${PKG_ROOT}" "${DEB_PATH}"
echo "Built Debian package: ${DEB_PATH}"
