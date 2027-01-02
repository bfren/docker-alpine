# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [4.1.5] - 2027-01-02

### Changed

- figlet 2.2.5 and Nushell 0.118.0 are rebuilt (bfren-bin builds
  [270102](https://github.com/bfren/figlet/releases/tag/v270102) and
  [270102](https://github.com/bfren/nushell/releases/tag/v270102)). The executables are unchanged.

### Security

- BusyBox 1.38.0 is now bfren-bin build [270102](https://github.com/bfren/busybox/releases/tag/v270102), which fixes
  three vulnerabilities. This affects the images for every Alpine version.
  - CVE-2025-60876 - header injection in `wget`, which now refuses URLs containing unencoded spaces or control
    characters.
  - CVE-2026-124747 - heap overflow in `wget` when resuming an FTP download.
  - CVE-2026-38755 - unlimited function recursion in `ash`, which now stops with an error when function calls are nested
    1,000 deep.

## [4.1.4] - 2026-12-23

### Fixed

- `bf tz` set the timezone again when it was already set, instead of leaving it alone (since 4.1.3).

## [4.1.3] - 2026-12-23

### Changed

- `tzdata` is now part of the image, so `bf tz` sets any timezone without installing anything - it no longer needs
  network access. Applications that convert between timezones also work without installing `tzdata` themselves. This
  adds about 1.5 MB to the image.
- The saved environment is kept in `$BF_ETC/env.d`. `BF_ETC` is `/etc/bf` in the image, so nothing changes unless you
  set `BF_ETC` yourself - `bf env` and `withenv` then use the store in that folder.

### Removed

- `bf tz clean`, which removed `tzdata` again after the timezone was set.

### Fixed

- Tests that used the saved environment, or searched `/tmp`, could fail at random when `/test` ran them alongside the
  others ([#193](https://github.com/bfren/docker-alpine/issues/193)).

## [4.1.2] - 2026-12-21

### Changed

- Nushell is updated to 0.118.0 (build [`261221`](https://github.com/bfren/nushell/releases/tag/v261221)). The `bf`
  module works as before, but your own Nushell scripts may need changes - see the
  [Nushell 0.118.0 release notes](https://www.nushell.sh/blog/2026-12-19-nushell_v0_118_0.html). For example,
  `http get --full --allow-errors` no longer throws an error when it can't connect: it returns a record with an empty
  `status` and an `error` message, so a `try` / `catch` around it needs to check `status` as well.
- The image is about 26 MB bigger (11 MB compressed), because the Nushell 0.118.0 executable is bigger.

## [4.1.1] - 2026-12-16

### Changed

- Alpine 3.25 is updated to [3.25.1](https://alpinelinux.org/posts/alpine-3.25.1-released/), so the `alpine3.25` tags
  move to it and it is published as `alpine3.25.1`.

### Security

- BusyBox 1.38.0 is now bfren-bin build [261216](https://github.com/bfren/busybox/releases/tag/v261216), which fixes a
  use-after-free in `awk` (CVE-2026-38753). This affects the images for every Alpine version.

## [4.1.0] - 2026-12-05

### Added

- Alpine 3.25 (3.25.0), tagged `alpine3.25`, `alpine3.25-4.1` and so on.

### Changed

- `latest`, `4`, `4.1` and `4.1.0` are now built on Alpine 3.25 instead of 3.24. To stay on 3.24, use the
  `alpine3.24` tags.
- BusyBox 1.38.0 (was 1.37.0), from bfren-bin build [261205](https://github.com/bfren/busybox/releases/tag/v261205).
- figlet 2.2.5 and Nushell 0.117.0 are rebuilt on Alpine 3.25 (bfren-bin builds
  [261205](https://github.com/bfren/figlet/releases/tag/v261205) and
  [261205](https://github.com/bfren/nushell/releases/tag/v261205)). Their versions are unchanged.

## [4.0.5] - 2026-12-03

### Fixed

- The 4.0.4 images for Alpine 3.21 to 3.24 have Alpine's own BusyBox instead of the bfren build, so `envdir` and other
  applets are missing and `bf env load` fails - as does anything that uses it, such as `bf-build-add` in an image built
  on them. Upgrading packages during the build replaced `/bin/busybox` when Alpine released a new busybox package.
  Packages are now upgraded before the bfren BusyBox is installed. The Alpine 3.20 images were not affected.

## [4.0.4] - 2026-12-03

### Added

- `bf pkg install --fallback-revision` (`-r`): if a package pinned to an exact Alpine build (e.g. `nginx=1.28.3-r9`) is
  missing from an architecture's repository, the newest build of the same version (`nginx~1.28.3`) is installed
  instead, with a warning - so one architecture whose repository is behind does not stop the build.
- `bf pkg installed <name>` returns the installed version of a package (e.g. `1.28.3-r9`).

## [4.0.3] - 2026-11-25

### Changed

- BusyBox, figlet and Nushell are rebuilt (build `261125`) on Alpine 3.24.4. Their versions are unchanged -
  [BusyBox 1.37.0](https://github.com/bfren/busybox/releases/tag/v261125),
  [figlet 2.2.5](https://github.com/bfren/figlet/releases/tag/v261125) and
  [Nushell 0.117.0](https://github.com/bfren/nushell/releases/tag/v261125).

### Fixed

- README: the Quickstart is now numbered steps, and says that `bf-install` deletes the installation script after running
  it.
- README: the `docker run` example now uses the Quay.io image, like the rest of the examples.

## [4.0.2] - 2026-11-10

### Changed

- Nushell is updated to 0.117.0 (build [`261110.2`](https://github.com/bfren/nushell/releases/tag/v261110.2)). The
  `bf` module works as before, but your own Nushell scripts may need changes - see the
  [Nushell 0.117.0 release notes](https://www.nushell.sh/blog/2026-11-09-nushell_v0_117_0.html). For example,
  `filter`, `let-env` and the `--ignore-errors` flag of `get`, `select` and `reject` are removed (use `where`,
  `$env.X =` and `--optional`), and `hide-env` can no longer hide `CURRENT_FILE` or `FILE_PWD`.

## [4.0.1] - 2026-11-06

### Changed

- BusyBox, figlet and Nushell are rebuilt (build `261106.3`) on Alpine 3.24.4. Their versions are unchanged
  (BusyBox 1.37.0, figlet 2.2.5, Nushell 0.116.1), and so are BusyBox's applets and Alpine patches - the patches
  are now stored with the build instead of downloaded during it.

### Deprecated

- Alpine 3.21 reached the end of its support on 2026-11-01. Its images are still built, but no longer receive Alpine
  security fixes - avoid them for anything new.

### Security

- Alpine is updated to 3.21.10, 3.22.8, 3.23.8 and 3.24.4 (3.20 stays at 3.20.10), which include security fixes - see
  the [Alpine release notes](https://alpinelinux.org/posts/alpine-3.21.10-3.22.8-3.23.8-3.24.4-released/).

## [4.0.0] - 2026-11-05

### Changed

- Build stages now use `quay.io/bfren-bin/alpine` instead of `alpine` from Docker Hub.
- Images are built and published by the shared `bfren/docker` build workflow (`build.yml`), replacing the separate
  `dev.yml` and `publish.yml` workflows.
- `bf del old --type` now defaults to `f` (files) - before, leaving it out gave an `Unknown type` error.
- `bf clean` takes its default cache directories from `bf pkg caches`, so an image with another package manager only
  needs its own `pkg.nu`.
- BusyBox applets are installed as symlinks instead of hard links, so they cannot be split from `/bin/busybox` when
  layers are copied or cached.

### Removed

- **Breaking:** images for Alpine 3.15, 3.16, 3.17, 3.18 and 3.19 are no longer built. Supported versions are now
  Alpine 3.20 to 3.24.

### Fixed

- `/etc/nu` is no longer world-writable - files are now `0644` and directories `0755`.
- Tests are no longer copied back into the image after `bf-install` removes them.
- Environment variables with several lines (e.g. a certificate) no longer stop the container starting, or create
  extra variables from their lines. They are saved in full, but loaded as their first line, as before.
- `bf string format` no longer gives an "unmatched placeholders" error when a value contains braces, and no longer
  replaces placeholders inside values it has already inserted. It now uses Nushell's `format pattern`, so braces in
  the template that are not part of a placeholder give an error.
- `bf del old` no longer gives an error when the directory is empty. As before, it never deletes hidden files or
  directories.
- `SHLVL` is no longer saved to the environment store - it is set by the shell running `/init`.

### Security

- The environment store `/etc/bf/env.d` is no longer writable by every user - only root can write to it. Before, any
  user could set a variable such as `PATH` that root scripts then loaded.
- **Breaking:** `bf env set` must now run as root, because only root can write to the environment store.

[4.1.5]: https://github.com/bfren/docker-alpine/compare/v4.1.4...v4.1.5
[4.1.4]: https://github.com/bfren/docker-alpine/compare/v4.1.3...v4.1.4
[4.1.3]: https://github.com/bfren/docker-alpine/compare/v4.1.2...v4.1.3
[4.1.2]: https://github.com/bfren/docker-alpine/compare/v4.1.1...v4.1.2
[4.1.1]: https://github.com/bfren/docker-alpine/compare/v4.1.0...v4.1.1
[4.1.0]: https://github.com/bfren/docker-alpine/compare/v4.0.5...v4.1.0
[4.0.5]: https://github.com/bfren/docker-alpine/compare/v4.0.4...v4.0.5
[4.0.4]: https://github.com/bfren/docker-alpine/compare/v4.0.3...v4.0.4
[4.0.3]: https://github.com/bfren/docker-alpine/compare/v4.0.2...v4.0.3
[4.0.2]: https://github.com/bfren/docker-alpine/compare/v4.0.1...v4.0.2
[4.0.1]: https://github.com/bfren/docker-alpine/compare/v4.0.0...v4.0.1
[4.0.0]: https://github.com/bfren/docker-alpine/compare/v3.5.3...v4.0.0
