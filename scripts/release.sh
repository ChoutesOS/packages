#!/usr/bin/env bash
# Build, sign and (optionally) publish the ChoutesOS pacman repository.
#
# Usage: scripts/release.sh [--publish]
#
# Environment:
#   GPG_FINGERPRINT  Fingerprint of the ChoutesOS signing key (required).
#   GPG_KEY_FILE     Optional file with the signing subkey to import first (used by CI).
#   GITHUB_REPOSITORY  Target repository for --publish (default: ChoutesOS/choutes-pkgs).
#
# Output is written to out/x86_64/. With --publish the files are uploaded to the
# "repo-x86_64" GitHub release, which packages.choutes.com redirects to.
set -euo pipefail

REPO_NAME="choutesos"
ARCH="x86_64"
TAG="repo-${ARCH}"
GH_REPO="${GITHUB_REPOSITORY:-ChoutesOS/choutes-pkgs}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT_DIR:-${ROOT}/out/${ARCH}}"
PUBLISH=0

case "${1:-}" in
  "") ;;
  --publish) PUBLISH=1 ;;
  *) echo "Usage: $0 [--publish]" >&2; exit 2 ;;
esac

: "${GPG_FINGERPRINT:?GPG_FINGERPRINT must be set to the signing key fingerprint}"

if [[ -n "${GPG_KEY_FILE:-}" ]]; then
  gpg --batch --quiet --import "${GPG_KEY_FILE}"
fi

# Use the signing subkey, so that the master key can stay offline.
SIGN_SUB="$(gpg --batch --with-colons --with-subkey-fingerprints --list-secret-keys "${GPG_FINGERPRINT}" \
  | awk -F: '$1=="ssb" && $2!~/[er]/ && $12~/s/ {want=1; next} want && $1=="fpr" {print $10; exit}')"
if [[ -z "${SIGN_SUB}" ]]; then
  echo "error: no usable signing subkey found for ${GPG_FINGERPRINT}" >&2
  exit 1
fi
SIGN_KEY="${SIGN_SUB}!"
echo "==> Signing with subkey ${SIGN_SUB}"

sign() {
  gpg --batch --yes --pinentry-mode loopback --passphrase '' \
    --detach-sign --no-armor --local-user "${SIGN_KEY}" --output "$1.sig" "$1"
}

rm -rf "${OUT}"
mkdir -p "${OUT}"

echo "==> Building packages"
for dir in "${ROOT}"/packages/*/; do
  [[ -f "${dir}PKGBUILD" ]] || continue
  echo "--> $(basename "${dir}")"
  ( cd "${dir}" && PKGDEST="${OUT}" makepkg --nodeps --force --noconfirm --clean --cleanbuild )
done

shopt -s nullglob
pkgs=("${OUT}"/*.pkg.tar.zst)
if (( ${#pkgs[@]} == 0 )); then
  echo "error: no packages were built" >&2
  exit 1
fi

echo "==> Signing packages"
for pkg in "${pkgs[@]}"; do
  sign "${pkg}"
done

echo "==> Creating repository database"
repo-add "${OUT}/${REPO_NAME}.db.tar.zst" "${pkgs[@]}"
for kind in db files; do
  sign "${OUT}/${REPO_NAME}.${kind}.tar.zst"
  # GitHub release assets cannot be symbolic links, so use real copies.
  rm -f "${OUT}/${REPO_NAME}.${kind}" "${OUT}/${REPO_NAME}.${kind}.sig"
  cp "${OUT}/${REPO_NAME}.${kind}.tar.zst" "${OUT}/${REPO_NAME}.${kind}"
  cp "${OUT}/${REPO_NAME}.${kind}.tar.zst.sig" "${OUT}/${REPO_NAME}.${kind}.sig"
done
rm -f "${OUT}"/*.old "${OUT}"/*.old.sig

echo "==> Checking file names"
# GitHub rewrites other characters (for example ':' or '+') in asset names,
# which would break the database. Avoid epochs and '+' in versions and names.
for file in "${OUT}"/*; do
  name="$(basename "${file}")"
  if [[ ! "${name}" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "error: unsupported character in file name: ${name}" >&2
    exit 1
  fi
done

echo "==> Verifying signatures"
for sigfile in "${OUT}"/*.sig; do
  gpg --batch --verify "${sigfile}" "${sigfile%.sig}" 2>&1 | head -2
done

echo "==> Repository contents"
ls -l "${OUT}"

if (( PUBLISH )); then
  echo "==> Publishing to ${GH_REPO} (release ${TAG})"
  if ! gh release view "${TAG}" -R "${GH_REPO}" >/dev/null 2>&1; then
    gh release create "${TAG}" -R "${GH_REPO}" \
      --title "ChoutesOS package repository (${ARCH})" \
      --notes "Automatically generated pacman repository, served through packages.choutes.com. Do not download or edit these files manually." \
      --latest=false
  fi
  # Upload packages first and the database last, so the database never points to missing files.
  ( cd "${OUT}" && gh release upload "${TAG}" -R "${GH_REPO}" --clobber *.pkg.tar.zst *.pkg.tar.zst.sig )
  ( cd "${OUT}" && gh release upload "${TAG}" -R "${GH_REPO}" --clobber "${REPO_NAME}".db* "${REPO_NAME}".files* )
  # Remove assets that are no longer part of the repository.
  gh release view "${TAG}" -R "${GH_REPO}" --json assets --jq '.assets[].name' | while read -r name; do
    if [[ ! -e "${OUT}/${name}" ]]; then
      echo "removing stale asset: ${name}"
      gh release delete-asset "${TAG}" "${name}" -R "${GH_REPO}" --yes
    fi
  done
  echo "==> Published"
fi
