User cookbook
*************

.. contents:: Table of contents:
   :local:
   :depth: 2

Linux (from packages)
=====================

Ubuntu / Debian
---------------

Download debian packages from `latest release <https://github.com/roc-streaming/roc-toolkit/releases/latest>`_, go to the download directory, and run:

.. code::

    $ arch=$(dpkg --print-architecture)
    $ sudo apt install ./roc_*_${arch}.deb ./libroc_*_${arch}.deb ./libroc-dev_*_${arch}.deb

Packages are provided for amd64, arm64, and armhf (ARMv7, e.g. BeagleBone Black or Raspberry Pi 2 and newer running 32-bit OS). ARMv6 boards, like Raspberry Pi Zero and Raspberry Pi 1, are not covered; build from source for them (see :ref:`cross-compiling instructions <armv6-linux-gnueabihf>`).

The same amd64 and arm64 packages work on all supported Debian and Ubuntu releases (they are tested on Debian 12 and 13, and Ubuntu 22.04, 24.04, and 26.04).

For armhf, there are two sets of packages, because Debian 13 switched 32-bit architectures to 64-bit ``time_t``, which broke ABI compatibility with Debian 12. Packages with ``+deb12`` in the file name are for Debian 12, and ``+deb13`` are for Debian 13. Download only the set that matches your system.

Or install from package manager:

.. code::

    $ sudo apt install libroc-dev roc-toolkit-tools

Fedora
------

.. code::

    $ sudo dnf install roc-toolkit roc-toolkit-utils roc-toolkit-devel

Arch Linux
----------

.. code::

    $ sudo pacman -S roc-toolkit libpulse libsndfile sox

Alpine Linux
------------

.. code::

    $ sudo apk add roc-toolkit roc-toolkit-libs roc-toolkit-dev

NixOS
-----

.. code::

    $ nix-shell -p roc-toolkit

Linux (from sources)
====================

Ubuntu / Debian
---------------

.. code::

    # for Roc
    $ sudo apt-get install g++ pkg-config scons ragel gengetopt libuv1-dev libunwind-dev \
        libspeexdsp-dev libsox-dev libsndfile1-dev libssl-dev libpulse-dev

    # for 3rd-parties
    $ sudo apt-get install libtool intltool autoconf automake make cmake meson

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=openfec install

Fedora
------

.. code::

    # for Roc
    $ sudo dnf install gcc-c++ pkgconfig scons ragel gengetopt libuv-devel libunwind-devel \
        speexdsp-devel sox-devel libsndfile-devel openssl-devel pulseaudio-libs-devel

    # for 3rd-parties
    $ sudo dnf install libtool intltool autoconf automake make cmake

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=openfec install

openSUSE
--------

.. code::

    # for Roc
    $ sudo zypper install gcc-c++ scons ragel gengetopt libuv-devel libunwind-devel \
        speexdsp-devel sox-devel libsndfile-devel libopenssl-3-devel libpulse-devel

    # for 3rd-parties
    $ sudo zypper install pkg-config intltool libtool autoconf automake make cmake

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=openfec install

Centos
------

.. code::

    # for developer packages
    $ sudo yum install epel-release

    # for Roc
    $ sudo yum install gcc-c++ pkgconfig scons ragel gengetopt libunwind-devel \
        speex-devel sox-devel libsndfile-devel openssl11-devel pulseaudio-libs-devel

    # for 3rd-parties
    $ sudo yum install libtool intltool autoconf automake make cmake

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=libuv,libatomic_ops,openfec

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=libuv,libatomic_ops,openfec install

Arch Linux
----------

.. code::

    # for Roc
    $ sudo pacman -S gcc pkgconf scons ragel gengetopt libuv libunwind \
        speexdsp sox libsndfile openssl gsm libpulse

    # for 3rd-parties
    $ sudo pacman -S grep gawk libtool intltool autoconf automake make cmake

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=openfec install

Alpine Linux
------------

.. code::

    # for Roc
    $ sudo apk add g++ pkgconf scons ragel gengetopt libuv-dev libunwind-dev \
        speexdsp-dev sox-dev libsndfile-dev openssl-dev pulseaudio-dev

    # for 3rd-parties
    $ sudo apk add libtool autoconf automake make cmake

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=openfec install

NixOS
-----

.. code::

    # for Roc and 3rd-parties
    $ nix-shell

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec

Linux (cross-compile)
=====================

.. seealso::

   * :doc:`/portability/cross_compiling`
   * :doc:`/portability/tested_devices`

Raspberry Pi (64-bit)
---------------------

.. note::

   `toolchain image <https://hub.docker.com/r/rocstreaming/toolchain-aarch64-linux-gnu>`__

.. code::

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-aarch64-linux-gnu:gcc-14.2 \
          scons -Q \
            --host=aarch64-none-linux-gnu \
            --build-3rdparty=all \
            --disable-pulseaudio

    # install Roc binaries
    $ scp ./bin/aarch64-none-linux-gnu/roc-{recv,send,copy} <address>:/usr/bin
    $ scp ./bin/aarch64-none-linux-gnu/libroc.so.*.* <address>:/usr/lib

    # install Roc dependencies
    $ ssh <address> apt-get install libasound2 libpulse0 libltdl7 libatomic1

Raspberry Pi 2 and later (32-bit)
---------------------------------

.. note::

   `toolchain image <https://hub.docker.com/r/rocstreaming/toolchain-arm-linux-gnueabihf>`__

.. code::

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-arm-linux-gnueabihf:gcc-14.2 \
          scons -Q \
            --host=arm-none-linux-gnueabihf \
            --build-3rdparty=all \
            --disable-pulseaudio

    # install Roc binaries
    $ scp ./bin/arm-none-linux-gnueabihf/roc-{recv,send,copy} <address>:/usr/bin
    $ scp ./bin/arm-none-linux-gnueabihf/libroc.so.*.* <address>:/usr/lib

    # install Roc dependencies
    $ ssh <address> apt-get install libasound2 libpulse0 libltdl7 libatomic1

Raspberry Pi 1 and Zero (32-bit)
--------------------------------

.. note::

   These boards use ARMv6 CPU, which is not supported by the Arm GNU Toolchain. See :ref:`armv6-linux-gnueabihf` for details.

.. code::

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # install toolchain (on Debian or Ubuntu)
    $ apt-get install gcc-arm-linux-gnueabihf g++-arm-linux-gnueabihf

    # build libraries and tools
    $ scons -Q \
        --host=arm-linux-gnueabihf \
        --build-3rdparty=all \
        --disable-pulseaudio \
        --disable-openssl \
        CFLAGS="-march=armv6 -mfpu=vfp -mfloat-abi=hard" \
        CXXFLAGS="-march=armv6 -mfpu=vfp -mfloat-abi=hard"

    # install Roc binaries
    $ scp ./bin/arm-linux-gnueabihf/roc-{recv,send,copy} <address>:/usr/bin
    $ scp ./bin/arm-linux-gnueabihf/libroc.so.*.* <address>:/usr/lib

    # install Roc dependencies
    $ ssh <address> apt-get install libasound2 libpulse0 libltdl7 libatomic1

OpenWrt (MIPS32 24Kc, Artheos, musl)
------------------------------------

.. note::

   `toolchain image <https://hub.docker.com/r/rocstreaming/toolchain-mips-openwrt-linux-atheros>`__

.. code::

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-mips-openwrt-linux-atheros:25.12 \
          scons -Q \
            --host=mips-openwrt-linux-musl \
            --build-3rdparty=all \
            --disable-libunwind \
            --disable-pulseaudio \
            --disable-sox

    # install Roc binaries
    $ scp ./bin/mips-openwrt-linux-musl/roc-{recv,send,copy} <address>:/usr/bin
    $ scp ./bin/mips-openwrt-linux-musl/libroc.so.*.* <address>:/usr/lib

    # install Roc dependencies
    $ ssh <address> opkg install libstdcpp librt libatomic alsa-lib

macOS
=====

Prerequisites:

* Install `XCode Command Line Tools <https://www.freecodecamp.org/news/install-xcode-command-line-tools/>`_
* Install `Homebrew <https://brew.sh/>`_

Then you can run the following commands:

.. code::

    # for Roc
    $ brew install pkg-config scons ragel gengetopt libuv speexdsp sox libsndfile openssl@3

    # for 3rd-parties
    $ brew install libtool autoconf automake make cmake

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libraries and tools
    $ scons -Q --build-3rdparty=openfec PKG_CONFIG=`brew --prefix`/bin/pkg-config

    # install libraries and tools
    $ sudo scons -Q --build-3rdparty=openfec PKG_CONFIG=`brew --prefix`/bin/pkg-config install

Android
=======

.. seealso::

   * `Roc Droid <https://github.com/roc-streaming/roc-droid>`_ (android app)
   * `Roc Java <https://github.com/roc-streaming/roc-java>`_ (JAR and AAR shipped with precompiled libroc)
   * :doc:`/portability/cross_compiling`

Building C library for Android using Docker
-------------------------------------------

.. note::

   `toolchain image <https://hub.docker.com/r/rocstreaming/toolchain-linux-android>`__

.. code::

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libroc.so for 64-bit ARM, API level 28
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-linux-android \
          scons -Q \
            --disable-tools \
            --compiler=clang \
            --host=aarch64-linux-android28 \
            --build-3rdparty=all

    # build libroc.so for 32-bit ARM, API level 28
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-linux-android \
          scons -Q \
            --disable-tools \
            --compiler=clang \
            --host=armv7a-linux-androideabi28 \
            --build-3rdparty=all

    # build libroc.so for 64-bit Intel, API level 28
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-linux-android \
          scons -Q \
            --disable-tools \
            --compiler=clang \
            --host=x86_64-linux-android28 \
            --build-3rdparty=all

    # build libroc.so for 32-bit Intel, API level 28
    $ docker run -t --rm -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/toolchain-linux-android \
          scons -Q \
            --disable-tools \
            --compiler=clang \
            --host=i686-linux-android28 \
            --build-3rdparty=all

Building C library for Android natively
---------------------------------------

Prerequisites:

* Install `Android SDK command-line tools <https://github.com/codepath/android_guides/wiki/Installing-Android-SDK-Tools>`_, in particular ``sdkmanager``.

* Ensure that ``sdkmanager`` is in ``PATH`` and working.

* Ensure that ``ANDROID_HOME`` is exported and points to the root directory of Android SDK.

* Install ``scons``.

Then you can run the following commands:

.. code::

    # install Android components (you can use higher versions)
    $ sdkmanager 'platforms;android-29'
    $ sdkmanager 'build-tools;28.0.3'
    $ sdkmanager 'ndk;21.4.7075529'
    $ sdkmanager 'cmake;3.10.2.4988404'

    # add toolchains to PATH
    $ export PATH="$ANDROID_HOME/ndk/21.4.7075529/toolchains/llvm/prebuilt/darwin-x86_64/bin:$PATH"

    # clone repo
    $ git clone https://github.com/roc-streaming/roc-toolkit.git
    $ cd roc-toolkit

    # build libroc.so for 64-bit ARM, API level 24
    $ scons -Q \
          --disable-soversion \
          --disable-tools \
          --build-3rdparty=all \
          --compiler=clang \
          --host=aarch64-linux-android29

    # build libroc.so for 32-bit ARM, API level 24
    $ scons -Q \
          --disable-soversion \
          --disable-tools \
          --build-3rdparty=all \
          --compiler=clang \
          --host=armv7a-linux-androideabi24

    # build libroc.so for 64-bit Intel, API level 24
    $ scons -Q \
          --disable-soversion \
          --disable-tools \
          --build-3rdparty=all \
          --compiler=clang \
          --host=x86_64-linux-android29

    # build libroc.so for 32-bit Intel, API level 24
    $ scons -Q \
          --disable-soversion \
          --disable-tools \
          --build-3rdparty=all \
          --compiler=clang \
          --host=i686-linux-android29
