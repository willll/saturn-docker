#!/bin/bash
set -e

if [[ $# -eq 0 ]] ; then
    echo 'Please provide a version of GCC to build'
    exit 1
fi

# SRL is built with -std=c++23, which needs GCC 11 or newer
SRL_ARG=()
if [[ ${1%%.*} -lt 11 ]]; then
  SRL_ARG=(--build-arg INSTALL_SRL_LIB=0)
fi

# Build the container
docker build --no-cache --progress=plain \
              --build-arg MAKEFLAGS_ARG="$MAKEFLAGS" \
              "${SRL_ARG[@]}" \
              --build-arg GCC_VERSION_ARG=$1 \
              -t willll/saturn-docker:gcc_$1 . --file ./Dockerfile || exit 1

./test.sh willll/saturn-docker:gcc_$1 || exit 1

# Publish to Dpcker hub
if [[ -n "$2" ]] && [[ "PUSH" == "$2" ]]; then
  docker push willll/saturn-docker:gcc_$1 || exit 1
fi

exit 0
