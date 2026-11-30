#!/bin/bash
set -e

if [ $INSTALL_SBL_LIB -eq 1 ]; then

	if [ ! -d $SATURN_TMP ]; then
		mkdir -p $SATURN_TMP
	fi

	# SBL 6.01 (latest module: GFS/STM 2.10, 1996-02-01)
	gdown 1Nz-aCEe9U3Rxc9QUn3IA6rMP4GY_EwSZ -O "$SATURN_TMP/sbl6.zip"

	if [ ! -f "$SATURN_TMP/sbl6.zip" ]; then
	    echo "$SATURN_TMP/sbl6.zip not downloaded."
	    exit 1
	fi

	echo "1dcd4a44bc40c2c2a42528e9e32114b8b4b6ec1ec0030d9424501b04d427458e  $SATURN_TMP/sbl6.zip" | sha256sum -c -

	unzip $SATURN_TMP/sbl6.zip -d $SATURN_TMP

fi

exit 0
