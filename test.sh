#!/bin/bash
# Smoke test of a built image: ./test.sh <image>
set -e

image=${1:?usage: ./test.sh <image>}

# The default command must keep the container running: it is how SSH is served
c=$(docker run -d "$image")
trap 'docker rm -f "$c" >/dev/null' EXIT
# 30 seconds: a broken image can take more than 6 to exit
if timeout 30 docker wait "$c" >/dev/null; then
  echo "FAIL: the default command exited"
  docker logs "$c"
  exit 1
fi
echo "OK: the default command keeps running"

# sgl.h includes sl_def.h: it must compile whether SBL is installed or not
docker exec "$c" bash -c '
  if [ ! -f "$SATURN_SGL/include/sgl.h" ]; then echo "SKIP: SGL not installed"; exit 0; fi
  echo "#include <sgl.h>" | "$CC" -std=gnu11 -DMODEL_S -D_SH -fsyntax-only \
    -I"$SATURN_SGL/include" -I"$SATURN_SBL/segalib/include" -x c - \
    && echo "OK: sgl.h compiles"'
