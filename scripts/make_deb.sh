#! /usr/bin/env bash

set -euo pipefail

function print_msg() {
    printf '\033[1;34m%s\033[0m\n' "$*" 1>&2
}

function run_cmd() {
    print_msg "-- $*"
    "$@" || exit 1
}

function docker_cmd() {
    run_cmd docker run --rm -t --pull always \
           --platform "$docker_platform" \
           -e "DEB_VERSION_SUFFIX=$deb_version_suffix" \
           -w "$(pwd)" \
           -v "$(pwd):$(pwd)" \
           "$@"
}

build_image="ubuntu:22.04"
deb_version_suffix=""

cd "$(dirname "$0")/.."

action="${1:-}"
target="${2:-}"

usage="usage: $0 [build] [amd64|arm64|armhf-bookworm|armhf-trixie]"

case "$action" in
    ""|build|build_in_docker)
        ;;
    *)
        echo "$usage" 1>&2
        exit 1
        ;;
esac

if [ "$action" != build_in_docker ]; then
    if [ -z "$target" ]; then
        case "$(uname -m)" in
            x86_64)
                target=amd64
                ;;
            aarch64|arm64)
                target=arm64
                ;;
            *)
                echo "unsupported host architecture, specify target explicitly" 1>&2
                echo "$usage" 1>&2
                exit 1
                ;;
        esac
    fi

    # Non-native architectures are run via qemu-user (binfmt_misc must be set up).
    case "$target" in
        amd64)
            docker_platform="linux/amd64"
            ;;
        arm64)
            docker_platform="linux/arm64"
            ;;
        armhf-bookworm)
            docker_platform="linux/arm/v7"
            build_image="debian:bookworm"
            deb_version_suffix="+deb12"
            ;;
        armhf-trixie)
            docker_platform="linux/arm/v7"
            build_image="debian:trixie"
            deb_version_suffix="+deb13"
            ;;
        *)
            echo "$usage" 1>&2
            exit 1
            ;;
    esac
fi

if [ "$action" = "build" ] || [ "$action" = "" ] ; then
    run_cmd ./scripts/update_packages.py
    docker_cmd "$build_image" \
        scripts/make_deb.sh build_in_docker
    print_msg "Packages built."
fi

if [ "$action" = "build_in_docker" ]; then
    export DEBIAN_FRONTEND=noninteractive

    run_cmd apt-get update

    run_cmd apt-get install -y --no-install-suggests \
            build-essential debhelper devscripts dh-exec \
            $(grep -Po '(?<=Build-Depends:).*' debian/control \
                | egrep -o '[a-zA-Z][a-zA-Z0-9+-]+' | tr '\n' ' ')

    run_cmd apt-get clean

    # inside docker, suffix comes from the environment; it's applied to a temporary
    # copy of changelog version, so that the working tree is left intact
    deb_version_suffix="${DEB_VERSION_SUFFIX:-}"

    if [ -n "$deb_version_suffix" ]; then
        run_cmd cp debian/changelog /tmp/changelog.orig
        trap 'cp /tmp/changelog.orig debian/changelog' EXIT
        run_cmd sed -i "1s/^\(roc-toolkit ([^)]*\))/\1${deb_version_suffix})/" \
                debian/changelog
    fi

    run_cmd dpkg-buildpackage -b -rfakeroot -us -uc

    run_cmd mkdir -p dist
    run_cmd rm -f dist/*"${deb_version_suffix}"_"$(dpkg --print-architecture)".deb

    run_cmd mv ../*.deb dist
    run_cmd rm -f dist/*-dbgsym_*.deb

    run_cmd chown -R 1000:1000 dist
fi
