#!/bin/bash
set -euo pipefail

: "${SATURN_SATCONV:?SATURN_SATCONV is not set}"
: "${SATURN_TMP:?SATURN_TMP is not set}"

if ! command -v git >/dev/null 2>&1; then
	echo "git is required but not installed" >&2
	exit 1
fi

if ! command -v make >/dev/null 2>&1; then
	echo "make is required but not installed" >&2
	exit 1
fi

if [ ! -d "$SATURN_SATCONV" ]; then
	mkdir -p "$SATURN_SATCONV"
fi

#
# Download
#
git clone https://git.sr.ht/~ndiddy/satconv/ "$SATURN_TMP/tmp"
git -C "$SATURN_TMP/tmp" checkout df959258cf3e4caac694f83e507817e8820be4e8

#
# build satconv
#

make -f "$SATURN_TMP/tmp/Makefile" \
		-C "$SATURN_TMP/tmp/" ${MAKEFLAGS:-}

cp "$SATURN_TMP/tmp/satconv" "$SATURN_TMP/tmp/readme.txt" "$SATURN_TMP/tmp/license.txt" "$SATURN_SATCONV"

rm -rf "$SATURN_TMP/tmp"

exit 0
