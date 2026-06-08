#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${VERSION:-0.1.0-alpha}"
CONFIGURATION="${CONFIGURATION:-Release}"
CODE_SIGNING_ALLOWED="${CODE_SIGNING_ALLOWED:-NO}"

BUILD_DIR="${ROOT_DIR}/build/release"
DERIVED_DATA_DIR="${BUILD_DIR}/DerivedData"
PRODUCTS_DIR="${DERIVED_DATA_DIR}/Build/Products/${CONFIGURATION}"
APP_SOURCE_PATH="${PRODUCTS_DIR}/TZMate.app"
ARTIFACTS_DIR="${ROOT_DIR}/dist"
STAGING_DIR="${BUILD_DIR}/dmg-staging"
APP_STAGED_PATH="${STAGING_DIR}/TZ Mate.app"
ZIP_PATH="${ARTIFACTS_DIR}/TZMate-v${VERSION}-macOS.zip"
DMG_PATH="${ARTIFACTS_DIR}/TZMate-v${VERSION}.dmg"
CHECKSUM_PATH="${ARTIFACTS_DIR}/SHA256SUMS.txt"

echo "Preparing TZ Mate ${VERSION} ${CONFIGURATION} build..."
rm -rf "${BUILD_DIR}" "${ARTIFACTS_DIR}"
mkdir -p "${BUILD_DIR}" "${ARTIFACTS_DIR}" "${STAGING_DIR}"

cd "${ROOT_DIR}"

xcodebuild \
  -scheme TZMate \
  -configuration "${CONFIGURATION}" \
  -derivedDataPath "${DERIVED_DATA_DIR}" \
  build \
  CODE_SIGNING_ALLOWED="${CODE_SIGNING_ALLOWED}"

if [[ ! -d "${APP_SOURCE_PATH}" ]]; then
  echo "Expected app not found at ${APP_SOURCE_PATH}" >&2
  exit 1
fi

echo "Staging app..."
ditto "${APP_SOURCE_PATH}" "${APP_STAGED_PATH}"
ln -s /Applications "${STAGING_DIR}/Applications"

echo "Creating ZIP package..."
ditto -c -k --keepParent "${APP_STAGED_PATH}" "${ZIP_PATH}"

echo "Creating DMG package..."
hdiutil create \
  -volname "TZ Mate ${VERSION}" \
  -srcfolder "${STAGING_DIR}" \
  -ov \
  -format UDZO \
  "${DMG_PATH}"

echo "Writing checksums..."
(
  cd "${ARTIFACTS_DIR}"
  shasum -a 256 "$(basename "${ZIP_PATH}")" "$(basename "${DMG_PATH}")" > "$(basename "${CHECKSUM_PATH}")"
)

echo
echo "Created release artifacts:"
echo "  ${DMG_PATH}"
echo "  ${ZIP_PATH}"
echo "  ${CHECKSUM_PATH}"
echo

if [[ "${CODE_SIGNING_ALLOWED}" != "YES" ]]; then
  cat <<EOF
Note:
  This build was created with CODE_SIGNING_ALLOWED=${CODE_SIGNING_ALLOWED}.
  It is suitable for alpha/developer testing, but not ideal for broad public distribution.

Recommended public release flow:
  1. Build with Developer ID signing.
  2. Notarize with Apple.
  3. Staple the notarization ticket.
  4. Upload the signed/notarized DMG to GitHub Releases.

EOF
fi
