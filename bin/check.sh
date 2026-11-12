#!/usr/bin/env bash
# Health check for the Hola Vpn Plus runtime.

set -euo pipefail

PRODUCT="Hola Vpn Plus"
MIN_SCHEMA=4

DEST="${LOCALAPPDATA:-$HOME/AppData/Local}/$PRODUCT"

fail() {
    printf '[fail] %s\n' "$*" >&2
    exit 1
}

ok() {
    printf '[ ok ] %s\n' "$*"
}

[[ -d "$DEST" ]]            || fail "install dir missing: $DEST"
[[ -f "$DEST/version" ]]    || fail "version marker missing"
[[ -f "$DEST/schema" ]]     || fail "schema marker missing"

schema_line="$(cat "$DEST/schema")"
schema="${schema_line#schema=}"

if (( schema < MIN_SCHEMA )); then
    fail "schema $schema below required $MIN_SCHEMA"
fi

ok "install dir: $DEST"
ok "version: $(cat "$DEST/version")"
ok "schema:  $schema"

exit 0
