#!/bin/bash
# seal: apply the OpenSSL CVE backports vendored in seal-openssl/ to the
# pristine OpenSSL 3.2.2 source tree in the current directory, in file-name
# order, the same way wheel-builder.yml's "Apply the sealed OpenSSL patches"
# step prepares the openssl-src tree every wheel leg bundles. ci.yml's macOS
# and Windows legs (seal-openssl-macos / seal-openssl-windows actions) run
# this between extracting the release tarball and Configure, so the OpenSSL
# they statically link is the one the sealed wheels ship.
#
# Usage: seal_apply_openssl_patches.sh <path to seal-openssl/>
set -euxo pipefail
export LC_ALL=C

# Same count wheel-builder.yml checks (SEAL_OPENSSL_PATCH_COUNT).
SEAL_OPENSSL_PATCH_COUNT=20

# Windows passes backslash paths, which bash would read as glob escapes.
PATCH_DIR="${1//\\//}"

# The seal-openssl/ patches arrive with the CVE patches. The unpatched base
# build (version patch only) has no seal-openssl/ directory and compiles the
# pristine OpenSSL release, exactly as the public wheels bundle it.
if ! compgen -G "$PATCH_DIR/*.patch" >/dev/null; then
    echo "seal: no seal-openssl patches in $PATCH_DIR (unpatched base build): building pristine OpenSSL 3.2.2"
    exit 0
fi

# Inside a git work tree `git apply` only patches paths below the current
# directory and silently skips the rest, so the tree must stand alone.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "$(pwd) is inside a git work tree; extract OpenSSL outside it" >&2
    exit 1
fi
test -f VERSION.dat
test -f crypto/pkcs7/pk7_smime.c

count=0
for p in "$PATCH_DIR"/*.patch; do
    echo "applying $(basename "$p")"
    # A Windows checkout with core.autocrlf=true turns the patch into CRLF,
    # which no longer matches the LF OpenSSL sources; strip the CRs, and keep
    # git from rewriting the patched files with CRLF on the way out.
    tr -d '\r' < "$p" | git -c core.autocrlf=false apply --verbose -
    count=$((count + 1))
done
test "$count" -eq "$SEAL_OPENSSL_PATCH_COUNT"

# Same fix-line gate as wheel-builder.yml (CVE-2026-45447: PKCS7_verify()
# frees only the BIOs it pushed, never the caller-owned indata BIO).
grep -F 'while (p7bio != NULL && p7bio != indata) {' crypto/pkcs7/pk7_smime.c
