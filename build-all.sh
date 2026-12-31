#!/bin/bash
# ./build-all.sh [PUSH]
# Builds the current tags of Documentation/DockerHub.md: keep both lists the same
set -e

declare -a versions=("8.4.0"
                      "9.5.0"
                      "10.4.0"
                      "13.3.0"
                      "14.2.0"
                      "14.3.0"
                      "14.4.0"
                      "15.2.0"
                      "15.3.0"
                      "16.2.0"
                      )

failed=()
for version in "${versions[@]}"
do
    echo "Building : $version"
    ./build.sh "$version" "$1" || failed+=("$version")
done

if [[ ${#failed[@]} -gt 0 ]]; then
  echo "FAILED: ${failed[*]}"
  exit 1
fi

exit 0
