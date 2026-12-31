#!/bin/bash
set -e

if [ $INSTALL_M68K_GCC -eq 1 ]; then

	# Fetch only the pinned commit: the history is large
	git init "$BUILD_FOLDER"
	git -C "$BUILD_FOLDER" fetch --depth 1 https://github.com/willll/Saturn-SDK-GCC-M68K.git 2fcff812130825b5deef9d6b47f3c4e6b8cc1d9f
	git -C "$BUILD_FOLDER" checkout FETCH_HEAD

	chmod 777 "$BUILD_FOLDER"/*.sh

	dos2unix "$BUILD_FOLDER"/*

	chmod +x "$BUILD_FOLDER"/*.sh

fi

exit 0
