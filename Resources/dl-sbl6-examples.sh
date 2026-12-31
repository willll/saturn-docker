#!/bin/bash
set -e

if [ $INSTALL_SBL_LIB -eq 1 ] && [ $INSTALL_SBL_EXAMPLES -eq 1 ]; then

	if [ ! -d $SATURN_TMP ]; then
		echo "$SATURN_TMP does not exist !"
		exit 1
	fi

	gdown 19nKbK6eFHh1cliyFYsBv-P2IGrWTc0Ci -O "$SATURN_TMP/examples.zip"

	if [ ! -f "$SATURN_TMP/examples.zip" ]; then
	    echo "$SATURN_TMP/examples.zip not downloaded."
	    exit 1
	fi

	echo "5e9c231d514bab1b327b13f44e44b2bdd631c1f3bd406ea3f114af7f469f770e  $SATURN_TMP/examples.zip" | sha256sum -c -

	unzip $SATURN_TMP/examples.zip -d $SATURN_TMP

fi

exit 0
