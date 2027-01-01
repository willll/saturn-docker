#!/bin/bash
set -e

# Every variable with a _ in its name, and these
env | grep -E '^([^=]+_[^=]*|PATH|LANG|LANGUAGE|CC|CXX|CXXFLAGS|AR|AS|LD|RANLIB|OBJCOPY|OBJFORMAT|TARGETMACH|BUILDMACH|INSTALLDIR|BUILDDIR|SEGALIB|SEGASGL|SEGASMP)=' >> /etc/environment
