#!/bin/bash
set -e

if [ $INSTALL_SRL_LIB -eq 1 ]; then

	if [ ! -d $SATURN_SRL ]; then
		echo "$SATURN_SRL does not exist !"
		exit 1
	fi

	# SRL adds -specs=nosys.specs only for GCC 14 exactly; 15 and newer need it too
	sed -i 's/^ifeq "$(GCCMAJORVERSION)" "14"$/ifeq ($(shell test $(GCCMAJORVERSION) -ge 14 \&\& echo y),y)/' $SATURN_SRL/saturnringlib/shared.mk
	grep -q 'GCCMAJORVERSION) -ge 14' $SATURN_SRL/saturnringlib/shared.mk

	cd $SATURN_SRL/Samples

	#
	# build Samples
	#
	# SRL's shared.mk deletes and relinks objects in one pass, so a parallel make races
	# Not buildall.bat: it only reports the result of the last sample
	export MAKEFLAGS=-j1
	for sample in */; do
		echo "BUILDING $sample"
		(cd "$sample" && ./compile.bat release) && continue
		case "$SRL_LIB_TAG/${GCC_VERSION%%.*}/$sample" in
			# Its Fxp has no matching Clamp()
			"0.9.2/"*"/VDP2 - ColorCalc/") ;;
			# Angle(int) calls a consteval constructor: needs GCC 14
			"0.9.2/13/Sound - CDDA/" | "0.9.2/13/VDP1 - 2D Sprite sphere/" | "0.9.2/13/VDP1 - 3D - "*" teapot/") ;;
			# Undefined std::__throw_* functions at link time
			"0.9.2/13/STL/") ;;
			*) exit 1 ;;
		esac
	done

	rm -rf "$SATURN_SRL/.git"

else
	echo "$(tput setaf 1)No SRL library will be built$(tput sgr 0)"

fi

exit 0
