# SPDX-License-Identifier: GPL-3.0-or-later
# ChoutesOS: the key that lets pacman install updates for the ChoutesOS Store and installer
# (see /usr/lib/choutesos/pacman-guard). Sourced by root helpers. choutesos_pacman_token makes
# a random key (once per helper), keeps it in /run/choutesos/pacman-tokens (readable by root
# only), exports it as CHOUTESOS_PACMAN_TOKEN, and removes it when the helper ends.
choutesos_pacman_token() {
  local dir=/run/choutesos/pacman-tokens
  if [[ "${CHOUTESOS_PACMAN_TOKEN:-}" =~ ^[0-9a-f]{64}$ && -f "${dir}/${CHOUTESOS_PACMAN_TOKEN}" ]]; then
    return 0
  fi
  install -d -m 755 /run/choutesos
  install -d -m 700 "${dir}"
  CHOUTESOS_PACMAN_TOKEN="$(od -An -tx1 -N32 /dev/urandom | tr -d ' \n')"
  install -m 600 /dev/null "${dir}/${CHOUTESOS_PACMAN_TOKEN}"
  export CHOUTESOS_PACMAN_TOKEN
  _CHOUTESOS_TOKEN_FILE="${dir}/${CHOUTESOS_PACMAN_TOKEN}"
  trap 'rm -f -- "${_CHOUTESOS_TOKEN_FILE}"' EXIT
}
