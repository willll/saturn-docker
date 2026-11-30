#!/bin/bash
set -e

if [ $INSTALL_SRL_LIB -eq 1 ]; then

	if [ ! -d $SATURN_SRL ]; then
		echo "$SATURN_SRL does not exist !"
		exit 1
	fi

	git clone --recurse-submodules -j2 -b $SRL_LIB_TAG --depth 1 https://github.com/ReyeMe/SaturnRingLib.git "$SATURN_SRL"
	pushd "$SATURN_SRL"
	./tools/scripts/getiso2raw.sh "v0.2.2"
	popd

fi

exit 0
