#!/usr/bin/env bash

# Only checks that cross-compilation works. Tests for aarch64 are run natively
# on arm64 worker (see linux-native scripts), so we don't run them in QEMU here.

set -eux -o pipefail

toolchain="aarch64-none-linux-gnu"

scons -Q \
    --enable-werror \
    --enable-tests \
    --enable-examples \
    --build-3rdparty=all,pulseaudio:10.0 \
    --host=${toolchain}
