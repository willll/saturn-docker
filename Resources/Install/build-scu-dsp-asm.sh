#!/bin/bash
set -euo pipefail

: "${SATURN_SCU_DSP:?SATURN_SCU_DSP is not set}"
: "${SATURN_TMP:?SATURN_TMP is not set}"

if ! command -v git >/dev/null 2>&1; then
	echo "git is required but not installed" >&2
	exit 1
fi

if ! command -v make >/dev/null 2>&1; then
	echo "make is required but not installed" >&2
	exit 1
fi

if [ ! -d "$SATURN_SCU_DSP" ]; then
	mkdir -p "$SATURN_SCU_DSP"
fi

#
# build scu-dsp-asm
#
git clone https://github.com/buhman/scu-dsp-asm.git "$SATURN_TMP/tmp"
git -C "$SATURN_TMP/tmp" checkout c88a3ec75c9076565cd7ea918708f6f98cfd11f6

make -f "$SATURN_TMP/tmp/Makefile" -C "$SATURN_TMP/tmp" ${MAKEFLAGS:-}

mv "$SATURN_TMP/tmp/scu-dsp-asm" "$SATURN_TMP/tmp/scu-dsp-dis" \
	"$SATURN_TMP/tmp/gen" "$SATURN_TMP/tmp/test" "$SATURN_SCU_DSP/"

rm -rf "$SATURN_TMP/tmp"

exit 0
