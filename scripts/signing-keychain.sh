#!/bin/zsh
# Puts the release signing certificate in a new keychain of its own and prints the certificate's SHA-1, which
# build-app.sh takes as SIGN_IDENTITY. It adds that keychain to the front of the user's keychain search list,
# because codesign only finds an identity there (its --keychain option does not). Meant for the release
# workflow's throwaway runner, not for a Mac you use.
#   MAC_SIGN_P12=<the .p12, base64> MAC_SIGN_P12_PASSWORD=<its password> scripts/signing-keychain.sh <new.keychain-db>
#
# Why a certificate at all: macOS ties the Accessibility permission to the app's designated requirement. Ad-hoc
# code's requirement is the hash of that exact build, so every update looked like a new app and lost the
# permission. Signed with one certificate, the requirement is "this bundle id, signed by this certificate", which
# stays the same from release to release.
set -euo pipefail
: "${MAC_SIGN_P12:?MAC_SIGN_P12 is not set: releases must be signed with the release certificate (see docs/DEVELOPING.md)}"
: "${MAC_SIGN_P12_PASSWORD:?MAC_SIGN_P12_PASSWORD is not set}"
KC="${1:?usage: signing-keychain.sh <new.keychain-db>}"
KC_PASS="$(uuidgen)"
P12="$(mktemp -d)/release.p12"
trap 'rm -rf "$(dirname "$P12")"' EXIT

print -rn -- "$MAC_SIGN_P12" | base64 --decode > "$P12"
security create-keychain -p "$KC_PASS" "$KC"
security set-keychain-settings -lut 3600 "$KC"
security unlock-keychain -p "$KC_PASS" "$KC"
security import "$P12" -k "$KC" -f pkcs12 -P "$MAC_SIGN_P12_PASSWORD" -T /usr/bin/codesign >&2
# Lets codesign use the key without a password prompt (there is no one to answer it in CI).
security set-key-partition-list -S apple-tool:,apple: -s -k "$KC_PASS" "$KC" >/dev/null
EXISTING=(${(f)"$(security list-keychains -d user | sed -e 's/^ *"//' -e 's/"$//')"})
security list-keychains -d user -s "$KC" "${EXISTING[@]}"

# The certificate is self-signed, so macOS does not list it as "valid"; codesign still signs with it when given
# its hash. Without -v, find-identity lists it.
HASH="$(security find-identity -p codesigning "$KC" | awk '/"Shift Happens Release"/ { print $2; exit }')"
[[ -n "$HASH" ]] || { echo "No \"Shift Happens Release\" identity in the certificate" >&2; exit 1; }
print -r -- "$HASH"
