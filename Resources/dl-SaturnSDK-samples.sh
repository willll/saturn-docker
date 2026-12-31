#!/bin/bash
set -e

if [ $INSTALL_SATURNSDK_SAMPLES -eq 1 ]; then

	git clone https://github.com/SaturnSDK/Saturn-SDK-Sample-00-Basic.git "$SATURN_SAMPLES"/Saturn-SDK-Sample-00-Basic
	git -C "$SATURN_SAMPLES"/Saturn-SDK-Sample-00-Basic checkout 1e9ef092d325a56db120e1555d131702dfc0311c
	git clone https://github.com/SaturnSDK/Saturn-SDK-Sample-01-Sprite.git "$SATURN_SAMPLES"/Saturn-SDK-Sample-01-Sprite
	git -C "$SATURN_SAMPLES"/Saturn-SDK-Sample-01-Sprite checkout 92004bb02e8a86c27efb9de0e5e7a1fa1a1e790e
	git clone https://github.com/SaturnSDK/Saturn-SDK-Sample-02-TexturedSprite.git "$SATURN_SAMPLES"/Saturn-SDK-Sample-02-TexturedSprite
	git -C "$SATURN_SAMPLES"/Saturn-SDK-Sample-02-TexturedSprite checkout 95e3e2e9f5bbba8784633616f4a9905bf67b9de9
	git clone https://github.com/SaturnSDK/Saturn-SDK-Sample-Common.git "$SATURN_SAMPLES"/Saturn-SDK-Sample-Common
	git -C "$SATURN_SAMPLES"/Saturn-SDK-Sample-Common checkout c8baf638b6c9047ddf11b2280afa88493e24eb56
	git clone https://github.com/SaturnSDK/Saturn-SDK-Sample-13-CDBrowser.git "$SATURN_SAMPLES"/Saturn-SDK-Sample-13-CDBrowser
	git -C "$SATURN_SAMPLES"/Saturn-SDK-Sample-13-CDBrowser checkout 9c3abe971a8b3073624fcc37b3509718db341a10

fi

exit 0
