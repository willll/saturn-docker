#!/bin/bash
set -e

if [ $INSTALL_SBL_LIB -eq 1 ] && [ $INSTALL_SBL_SAMPLES -eq 1 ]; then

	if [ ! -d $SATURN_TMP ]; then
		mkdir -p $SATURN_TMP
	fi

	cd $SATURN_TMP

	#
	# build segasmp
	#
	mkdir -p ${SATURN_TMP}/sbl6/segasmp/bin
	cmake -S $SATURN_TMP/sbl6/segasmp/ -B $SATURN_TMP/sbl6/segasmp/bin/ \
			-DCMAKE_TOOLCHAIN_FILE=$SATURN_CMAKE/sega_saturn.cmake \
			-DCMAKE_INSTALL_PREFIX=$SATURN_SBL \
			-DCMAKE_BUILD_TYPE=$BUILD_TYPE -G Ninja || exit 1
	ninja -f $SATURN_TMP/sbl6/segasmp/bin/build.ninja \
					-C $SATURN_TMP/sbl6/segasmp/bin/ $MAKEFLAGS || exit 1
	ninja -f $SATURN_TMP/sbl6/segasmp/bin/build.ninja \
					-C $SATURN_TMP/sbl6/segasmp/bin/ install $MAKEFLAGS || exit 1

else
	echo "$(tput setaf 1)No SBL Samples will be built$(tput sgr 0)"

fi

exit 0
