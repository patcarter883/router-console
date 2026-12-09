#!/usr/bin/env bash
# Wiring check for the connect window: a discovered router is not just listed,
# it can be used to connect. Single-click seeds the host field, and each row
# carries a Connect button (plus double-click) that starts the login with the
# discovered address rather than only copying text.
set -euo pipefail
cd "${1:-$(dirname "$0")/..}"

fail() { echo "FAIL: $1" >&2; exit 1; }

CONNECT=src/qml/Connect.qml
[ -f "$CONNECT" ] || fail "$CONNECT is missing"

grep -q 'function connectToDiscovered' "$CONNECT" \
    || fail "Connect.qml has no connectToDiscovered (discovered rows cannot connect)"
grep -q 'AppEngine.connectTo(' "$CONNECT" \
    || fail "Connect.qml never calls AppEngine.connectTo"
grep -q 'connectToDiscovered(target)' "$CONNECT" \
    || fail "the delegate does not wire a discovered target to connectToDiscovered"
grep -q 'onDoubleClicked: dialog.connectToDiscovered' "$CONNECT" \
    || fail "double-clicking a discovered router does not connect"
grep -q 'objectName: "discoveredConnect-' "$CONNECT" \
    || fail "discovered rows have no Connect button"

# The list itself stays discovery-driven: it renders the discovered model.
grep -q 'model: AppEngine.discoveredHosts' "$CONNECT" \
    || fail "the discovered list is not bound to AppEngine.discoveredHosts"

echo "connect-discovered: discovered routers are usable to connect"
