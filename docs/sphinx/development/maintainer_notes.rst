Maintainer notes
****************

.. contents:: Table of contents:
   :local:
   :depth: 1

Merging pull request
====================

Pull requests should be merged using `rgh.py <https://github.com/roc-streaming/roc-toolkit/blob/develop/scripts/rgh.py>`_ script, which does the following:

- Rebases PR on up-to-date develop branch.
- If requested, squashes all commits into one.
- Overwrites commit messages to add a link to related issue to each commit (e.g. "Implement feature" becomes "gh-123: Implement feature"). The issue number should be present is PR description or passed as command-line flag.
- Force-pushes updated commits to PR's branch.
- Asks GitHub to merge PR.

You should choose whether to merge by rebasing or squashing.

Merge PR by rebasing:

.. code::

   scripts/rgh.py merge_pr --rebase 123

Merge PR by rebasing and squashing all commits into one:

.. code::

   scripts/rgh.py merge_pr --squash 123

If PR description doesn't have a link to issue, the script will complain and fail. It will also fail if the issue does not have a milestone assigned. You can manually specify it:

.. code::

   scripts/rgh.py merge_pr --rebase 123 --issue 456 --milestone 0.9.9

The script will use given issue for commits and also will update PR and issue.

When squashing, you can overwrite commit message using ``--title`` option.

Showing pull request info
=========================

Show PR information, useful to do before running ``merge_pr``:

.. code::

   scripts/rgh.py show_pr 123

Rebasing develop on master
==========================

This is usually done before making release. It's needed only if some commits were cherry-picked to ``master`` after ``develop`` was rebased last time.

Update branches:

.. code::

   git switch master && git pull origin master
   git switch develop && git pull origin develop

Rebase ``develop`` on ``master``, preserving git authors and committers:

.. code::

   scripts/rgh.py stb_rebase master

Push to your fork:

.. code::

   git push -f <your fork> develop

When CI on your fork passes, push to origin:

.. code::

   git push -f origin develop

Updating master to develop
==========================

Before doing this, first ensure that branches are up-to-date and ``develop`` is rebased on ``master``.

Then fast-forward ``master`` to ``develop``:

.. code::

   git switch master
   git merge --ff-only develop

Creating release
================

Rename ``next`` milestone to ``1.2.3`` and close it. Create new ``next`` milestone.

Add new release to :doc:`changelog page </development/changelog>`.

Update version number in `version header <https://github.com/roc-streaming/roc-toolkit/blob/develop/src/public_api/include/roc/version.h>`_.

Update authors page:

.. code::

   scripts/update_authors.sh

Update specs for debian and rpm packages:

.. code::

   scripts/update_packages.py

Create and push tag:

.. code::

   git tag v1.2.3
   git push origin v1.2.3

When CI passes, go to `releases page <https://github.com/roc-streaming/roc-toolkit/releases>`_, add links to changelog and milestone to release description, and publish release.

Post announcement to matrix and, in case of big releases, to the mailing list.

Maintaining Docker images
=========================

Docker images used on CI are hosted in the `dockerfiles repo <https://github.com/roc-streaming/dockerfiles>`_. See :doc:`/development/continuous_integration` for the list of images, ``images.csv`` format, and basic ``make.py`` usage.

How images are built on CI
--------------------------

Images are built by `GitHub Actions <https://github.com/roc-streaming/dockerfiles/blob/main/.github/workflows/build.yml>`_ in the dockerfiles repo. The workflow runs on pull requests, on pushes to ``main``, monthly by schedule, and can be started manually.

Images are pushed to Docker Hub only on pushes to ``main`` in ``roc-streaming`` organization. Pull requests and forks only check that images can be built.

The workflow has the following jobs:

* ``x86/<image>:<tag>`` -- builds Linux images for x86_64 only, including all ``toolchain-*`` images, which contain x86_64 compiler binaries. Images are pushed with plain tags, e.g. ``rocstreaming/env-fedora:latest``.

* ``multiarch/<image>:<version>`` -- builds Linux images for both x86_64 and ARM64 on a single x86_64 runner (ARM64 is built under QEMU emulation) and pushes them as multi-arch images, e.g. ``rocstreaming/env-debian:trixie``. Docker then pulls the variant matching the host. Currently these are ``env-debian`` and ``env-ubuntu:24.04`` and later.

* ``windows/<image>`` -- builds Windows images (rows with ``windows`` in the last column of ``images.csv``) on Windows runner using ``make.py``.

Linux jobs use ``docker/build-push-action`` and keep build cache in GitHub Actions cache (``type=gha``), separately for each image and tag. The organization allows only actions owned by GitHub or roc-streaming, so these jobs use roc-streaming forks of the ``docker/*`` actions. Forks must have the upstream version tags (``v4``, ``v7``) copied to them; to upgrade, fetch tags from the ``docker`` upstream repo and push them to the fork.

Each Linux job builds one entry from its matrix. The entry defines image name, tag (or directory name, which is used as tag), dockerfile, build arguments, and whether the image should be also tagged as ``latest``. Note that Linux tags and arguments are defined in ``build.yml``, and ``images.csv`` is used only for local builds and for Windows images, so they should be kept in sync.

To add an image or tag to CI, add a matrix entry to ``x86`` job, or to ``multiarch`` job if it should also be built for ARM64. Also add it to ``images.csv``.

Docker Hub credentials are stored in ``DOCKER_USER`` and ``DOCKER_PASSWORD`` repository secrets.

Building images locally
-----------------------

Use ``make.py`` from the root of the dockerfiles repo. Arguments are image names, optionally with a tag:

.. code::

   ./make.py env-fedora toolchain-aarch64-linux-gnu:gcc-14.2

Print docker commands without running them:

.. code::

   ./make.py -n toolchain-mips-openwrt-linux-atheros

Build from scratch, without docker cache, and without re-pulling base image:

.. code::

   ./make.py --no-cache --no-pull env-ubuntu:24.04

Build ARM64 variant of a multi-arch image. On ARM64 host, it is built natively; on x86_64 host, it is built under QEMU emulation (requires ``qemu-user-static`` and ``binfmt-support``, and is slow):

.. code::

   DOCKER_DEFAULT_PLATFORM=linux/arm64 ./make.py env-debian:trixie

Note that ``toolchain-*`` images contain x86_64 compiler binaries and should be built only for amd64.

After building, check the image by running roc-toolkit CI script with it, from roc-toolkit directory:

.. code::

   scripts/ci_checks/docker.sh rocstreaming/toolchain-aarch64-linux-gnu:gcc-14.2 \
       scripts/ci_checks/linux-arm/aarch64-linux-gnu-gcc-14.2.sh

To publish images manually (requires ``docker login`` with access to ``rocstreaming`` organization), add ``--push``:

.. code::

   ./make.py --push env-fedora

Note that this pushes a single-platform image under the plain tag, replacing the multi-arch image published by CI, if there is one. Prefer letting CI publish images.
