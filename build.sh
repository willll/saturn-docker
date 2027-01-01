#!/bin/bash
set -e

if [[ $# -eq 0 ]] ; then
    echo 'Please provide a version of GCC to build'
    exit 1
fi

# The headers of SRL use static_assert(false) in templates, which needs GCC 13 or newer
SRL_ARG=()
if [[ ${1%%.*} -lt 13 ]]; then
  SRL_ARG=(--build-arg INSTALL_SRL_LIB=0)
fi

# Build the container
docker build --no-cache --progress=plain \
              --build-arg MAKEFLAGS_ARG="${MAKEFLAGS:--j $(nproc)}" \
              "${SRL_ARG[@]}" \
              --build-arg GCC_VERSION_ARG=$1 \
              -t willll/saturn-docker:gcc_$1 . --file ./Dockerfile || exit 1

./test.sh willll/saturn-docker:gcc_$1 || exit 1

# Publish to Dpcker hub
if [[ -n "$2" ]] && [[ "PUSH" == "$2" ]]; then
  # Retry: a network timeout must not waste the build
  for attempt in 1 2 3; do
    docker push willll/saturn-docker:gcc_$1 && exit 0
    [[ $attempt -eq 3 ]] || sleep 30
  done
  echo "FAIL: could not push. The image is built and tested: docker push willll/saturn-docker:gcc_$1"
  exit 1
fi

exit 0
