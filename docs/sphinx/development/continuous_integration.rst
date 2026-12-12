Continuous integration
**********************

.. contents:: Table of contents:
   :local:
   :depth: 2

Overview
========

GitHub Actions are configured to build ``master``, ``develop``, and ``feature/*`` branches, release tags, and pull requests. The build also runs weekly and can be started manually on any branch.

GitHub Actions build Roc for Linux, macOS, and Android. Linux workers run on x86_64 and arm64 hosts, and use Docker to run builds on several Linux distros. x86_64 worker also uses QEMU to run cross-compiled tests for ARMv7, arm64 worker runs tests natively, and Android emulator is used to run Android tests.

Docker images for continuous integration and cross-compilation are built using GitHub actions and pushed to Docker Hub. They are based on official upstream images, adding pre-installed packages required for our build. Dockerfiles for images are hosted in a separate GitHub repository.

Links:
 * `GitHub Actions page <https://github.com/roc-streaming/roc-toolkit/actions>`_
 * `GitHub Actions configuration <https://github.com/roc-streaming/roc-toolkit/blob/master/.github/workflows/build.yml>`_
 * `Docker Hub organization <https://hub.docker.com/u/rocstreaming/>`_
 * `Dockerfiles repo <https://github.com/roc-streaming/dockerfiles>`_

Docker images
=============

The following Docker images are used on our CI builds.

Linux native
------------

=================================== ===================== ============== ====================================
Image                               Base image            Architecture   Compilers
=================================== ===================== ============== ====================================
rocstreaming/env-ubuntu:26.04       ubuntu:26.04          x86_64, arm64  gcc-15, clang-21
rocstreaming/env-ubuntu:24.04       ubuntu:24.04          x86_64, arm64  gcc-13, clang-19, clang-16, clang-14
rocstreaming/env-ubuntu:22.04       ubuntu:22.04          x86_64         gcc-11, clang-14
rocstreaming/env-ubuntu:20.04       ubuntu:20.04          x86_64         gcc-9, clang-10
rocstreaming/env-ubuntu:18.04       ubuntu:18.04          x86_64         gcc-7, clang-6
rocstreaming/env-ubuntu:16.04       ubuntu:16.04          x86_64         gcc-5, gcc-4.8, clang-3.8, clang-3.5
rocstreaming/env-ubuntu:latest      ubuntu:26.04          x86_64, arm64  distro default
rocstreaming/env-ubuntu:nolibs      ubuntu:latest         x86_64         distro default
rocstreaming/env-debian:trixie      debian:trixie         x86_64, arm64  distro default
rocstreaming/env-debian:bookworm    debian:bookworm       x86_64, arm64  distro default
rocstreaming/env-debian:latest      debian:trixie         x86_64, arm64  distro default
rocstreaming/env-fedora             fedora:latest         x86_64         distro default
rocstreaming/env-opensuse           opensuse/leap:latest  x86_64         distro default
rocstreaming/env-archlinux          archlinux:latest      x86_64         distro default
rocstreaming/env-alpine             alpine:latest         x86_64         distro default
=================================== ===================== ============== ====================================

Images with multiple architectures are published as multi-arch images, and Docker pulls the variant matching the host. Both x86_64 and arm64 CI workers use the same image tags. Images that exist only for x86_64 (e.g. all toolchain images) are published as x86_64 images only.

Linux toolchains
----------------

================================================== ============= ====== ===========================
Image                                              Architecture  Libc   Compilers
================================================== ============= ====== ===========================
rocstreaming/toolchain-aarch64-linux-gnu           armv8-a       glibc  gcc-14.2
rocstreaming/toolchain-arm-linux-gnueabihf         armv7-a       glibc  gcc-14.2
rocstreaming/toolchain-mips-openwrt-linux-atheros  mips32 24Kc   musl   gcc-14.3, gcc-13.3, gcc-5.4
================================================== ============= ====== ===========================

Toolchain images contain x86_64 compiler binaries and are available only for x86_64 hosts.

Android toolchains
------------------

========================================== =========== =================================== =========
Image                                      APIs        ABIs                                Compilers
========================================== =========== =================================== =========
rocstreaming/toolchain-linux-android:ndk26 21-34       armeabi-v7a, arm64-v8a, x86, x86_64 clang-17
rocstreaming/toolchain-linux-android:ndk21 21-29       armeabi-v7a, arm64-v8a, x86, x86_64 clang-9
========================================== =========== =================================== =========

Full Android environment
------------------------

=============================== ===============================
Image                           JDK
=============================== ===============================
rocstreaming/env-android:jdk21  eclipse-temurin:21-jdk-jammy
rocstreaming/env-android:jdk17  eclipse-temurin:17-jdk-jammy
rocstreaming/env-android:latest eclipse-temurin:21-jdk-jammy
=============================== ===============================

How Docker images are built
===========================

`Docker images <https://github.com/roc-streaming/dockerfiles>`_ are built using `GitHub actions <https://github.com/roc-streaming/dockerfiles/blob/main/.github/workflows/build.yml>`_ and then pushed to Docker Hub. See :doc:`/development/maintainer_notes` for details on CI workflow and building images locally.

Linux images are built by the CI workflow itself, according to the matrix in ``build.yml``. Each image directory also contains one or several dockerfiles and ``images.csv`` file, which is used by ``make.py`` script to build images locally, and to build Windows images on CI. It has the following format:

.. code::

    DOCKERFILE;ARGS (comma-separated list);TAG[;OS]

This file defines what tags to build, path to dockerfile and build arguments for each tag. Build arguments are passed as ARGs to ``docker build``. The optional last column defines host OS for the tag (``linux`` or ``windows``, default is ``linux``); tags for other OS are skipped.

If the value in the first column is left empty, it defaults to ``Dockerfile`` is in the same directory as ``images.csv``. If the value in the last column is omitted, it defaults to the name of the directory which contains Dockerfile, e.g. if Dockerfile path is ``24.04/Dockerfile``, then tag defaults to ``24.04``.

Example:

.. code::

    DOCKERFILE;ARGS (comma-separated list);TAG
    24.10/Dockerfile;OPENWRT=24.10.0,GCC=13.3.0;24.10
    25.12/Dockerfile;OPENWRT=25.12.6,GCC=14.3.0;25.12
    25.12/Dockerfile;OPENWRT=25.12.6,GCC=14.3.0;latest

This file defines three tags: ``24.10``, ``25.12``, and ``latest``. Tags ``25.12`` and ``latest`` use the same ``25.12/Dockerfile`` and the same arguments ``OPENWRT`` and ``GCC``.

You can build an image(s) locally using:

.. code::

   ./make.py [OPTIONS...] [IMAGE[:TAG]...]

For example, to build all tags of ``env-ubuntu`` image:

.. code::

   ./make.py env-ubuntu

To build all tags of ``env-fedora`` image and two specific tags of ``env-ubuntu`` image:

.. code::

   ./make.py env-fedora env-ubuntu:20.04 env-ubuntu:22.04

To build all images:

.. code::

   ./make.py

For the full list of available options, run:

.. code::

   ./make.py --help

Running CI steps locally
========================

Run Linux native tests locally
------------------------------

CI steps for various Linux distros are fully dockerized and don't depend on GitHub Actions environment. It's easy to run them locally in exactly same environment as on CI.

You can find specific commands to run in ``build.yml`` file. Look for images that are named ``rocstreaming/env-*``. For example, this command will run Fedora build:

.. code::

   $ scripts/ci_checks/docker.sh rocstreaming/env-fedora \
       scripts/ci_checks/linux-native/fedora.sh

Under the hood, this command will run scons in docker:

.. code::

    $ docker run -t --rm --cap-add SYS_PTRACE -u "${UID}" -v "${PWD}:${PWD}" -w "${PWD}" \
        rocstreaming/env-fedora \
          scons --build-3rdparty=openfec,cpputest --enable-debug test

Explanation:

* ``-t`` allocates a pseudo-TTY to enable color output
* ``--rm`` removes the container when the command exits
* ``--cap-add SYS_PTRACE`` enables ptracing which is needed for clang sanitizers
* ``-u "${UID}"`` changes the UID inside the container from root to the current user
* ``-v "${PWD}:${PWD}"`` mounts the current directory into the container at the same path
* ``-w "${PWD}"`` chdirs into that directory

Run Linux QEMU tests locally
----------------------------

There are CI steps that do cross-compilation and then run tests in QEMU (in user space mode, i.e. on host kernel).

These steps are also fully dockerized and you can run them locally. They use docker images that have both cross-compilation toolchain and QEMU pre-installed.

You can find specific commands to run in ``build.yml`` file. Look for images that are named ``rocstreaming/toolchain-*``. For example, this command will run ARMv7 build:

.. code::

   $ scripts/ci_checks/docker.sh rocstreaming/toolchain-arm-linux-gnueabihf:gcc-14.2 \
       scripts/ci_checks/linux-arm/arm-linux-gnueabihf-gcc-14.2.sh

Note that ARM64 cross-compilation step only checks that the build succeeds. ARM64 tests are run natively on ARM64 worker, as part of Linux native tests (see above).

For more details, see :ref:`qemu`.

Run Android tests locally
-------------------------

CI steps for Android use emulator to run tests. You can do roughly the same locally using ``android_emu.sh`` script:

.. code::

   $ scripts/android_emu.sh test

This command will pull ``rocstreaming/env-android`` Docker image, install necessary Android components inside it, build Roc, start Android emulator, and run Roc tests on emulator.

For more details, see :ref:`android_docker`.
