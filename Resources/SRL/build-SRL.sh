#!/bin/bash
set -e

if [ "${DOCKER_BUILDKIT:-}" == "1" ]; then
	set -x
fi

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
	MAKEFLAGS=-j1 ./buildall.bat

else
	echo "$(tput setaf 1)No SRL library will be built$(tput sgr 0)"

fi

if [ "${DOCKER_BUILDKIT:-}" == "1" ]; then
	set +x
fi

exit 0
