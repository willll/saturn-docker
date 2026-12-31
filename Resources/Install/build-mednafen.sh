#!/bin/bash
set -euo pipefail

: "${SATURN_MEDNAFEN:?SATURN_MEDNAFEN is not set}"
: "${MEDNAFEN_SHA256:?MEDNAFEN_SHA256 is not set (the sha256 of the mednafen binary of MEDNAFEN_TAG)}"

if [ ! -d "$SATURN_MEDNAFEN" ]; then
	mkdir -p "$SATURN_MEDNAFEN"
fi

if ! command -v curl >/dev/null 2>&1; then
	echo "curl is required but not installed" >&2
	exit 1
fi

if ! command -v unzip >/dev/null 2>&1; then
	echo "unzip is required but not installed" >&2
	exit 1
fi

#
# build mednafen
#

MEDNAFEN_TAG_VAL="${1:-${MEDNAFEN_TAG:-v.01}}"

curl -fSL -o "$SATURN_MEDNAFEN/mednafen" "https://github.com/willll/mednafenSSDev/releases/download/${MEDNAFEN_TAG_VAL}/mednafen"
echo "$MEDNAFEN_SHA256  $SATURN_MEDNAFEN/mednafen" | sha256sum -c -
chmod +x "$SATURN_MEDNAFEN/mednafen"

mkdir -p "$SATURN_MEDNAFEN/firmware"

gdown 1miIZbAytFFRGlmL8H2gM8Hs__A3AC23P -O "$SATURN_MEDNAFEN/firmware/mpr-17933.bin"
         
gdown 1YvFP-7DCGq4AVd2Xo-HAaUQmikV6ufVT -O "$SATURN_MEDNAFEN/firmware/sega_101.bin"

sha256sum -c - <<EOF
96e106f740ab448cf89f0dd49dfbac7fe5391cb6bd6e14ad5e3061c13330266f  $SATURN_MEDNAFEN/firmware/mpr-17933.bin
dcfef4b99605f872b6c3b6d05c045385cdea3d1b702906a0ed930df7bcb7deac  $SATURN_MEDNAFEN/firmware/sega_101.bin
EOF

# For docker run --user: gdown makes files only their owner can read, and Mednafen writes in its folder
chmod -R a+rX "$SATURN_MEDNAFEN"
chmod a+w "$SATURN_MEDNAFEN"

exit 0
