#!/bin/bash
set -e

if [ $INSTALL_SBL63_LIB -eq 1 ]; then

	# SBL 6.3: SBL 6.2 with sources rebuilt for a modern sh-elf GCC, plus SGL 3.20; lowercase like SBL 6.01 (the zip holds an sbl63/ folder)
	gdown 12fRjuaR3qrycJPKPg3I6GI8dk4l64z87 -O "$SATURN_TMP/sbl63.zip"

	if [ ! -f "$SATURN_TMP/sbl63.zip" ]; then
	    echo "$SATURN_TMP/sbl63.zip not downloaded."
	    exit 1
	fi

	echo "d3dc6c056a6f41ab373d4168a08d4c7cac6ac8b01a30161b36468aa755d141cc  $SATURN_TMP/sbl63.zip" | sha256sum -c -

	unzip -q "$SATURN_TMP/sbl63.zip" -d "$SATURN_TMP"
	mv "$SATURN_TMP/sbl63" "$SATURN_SBL63"
	rm "$SATURN_TMP/sbl63.zip"

fi

exit 0
