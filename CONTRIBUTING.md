# Contributing to router-console

Read `AGENTS.md` and `PROJECT.md` first — the hard rules there (dev-VM safety,
the ubus/rpcd protocol boundary, minimal comments, thread-safe UI) apply to
every change, human or agent.

## Build and test

    cmake -B build -DCMAKE_BUILD_TYPE=Release
    cmake --build build
    ctest --test-dir build -LE vm-boot --output-on-failure

Integration tests need the local OpenWrt x86 dev VM (`docs/dev-vm-recipe.md`);
they skip with exit code 3 when it is not reachable. **Always** run
`ctest -LE vm-boot`. The `vm-boot` label (`discovery-after-boot`,
`uci-sqm-staged-reboot`) reboots the VM and kills every qemu on the host — run
those only in isolation, when you intend to take VM ownership. `make test`
wraps the safe invocation.

## Style

- C++20, Qt 6, 4-space indent, 100 columns. The canonical style is
  `.clang-format`.
- `make format FILES="src/foo.cpp src/foo.h"` reformats just those files with
  `.clang-format`. The legacy tree has not been reformatted wholesale; keep
  diffs focused and format only the files your change touches.
- `make tidy` runs `.clang-tidy` against `build/` (configure it first).
- `make check` configures a fresh build with `-DRC_WERROR=ON` and runs the
  non-VM suite — the same warnings-as-errors gate CI uses.

## Commits

Commit subjects follow the milestone prefix already used in `git log`:

    mNN: short imperative summary

Examples: `m16: 24 h at one minute buckets, measured against the paint budget`,
`m17: aim model — site aggregation, bearing maths, peak hold, marks`. Keep the
subject lowercase after the prefix, imperative, no trailing period. Put the why
in the body. History is carried by commit messages, not source comments
(`AGENTS.md` rule 5).

## SPDX headers

Every first-party `*.cpp`, `*.h` and `*.qml` file starts with exactly these two
lines, and nothing above them (see `docs/spdx-headers.md`):

    // SPDX-FileCopyrightText: 2026 the router-console authors
    // SPDX-License-Identifier: AGPL-3.0-or-later

## Plugins

A new custom app view is a directory under `plugins/` with `plugin.json` and its
QML view — no CMake or core-source change. `docs/plugins.md` is the manifest
contract; `tests/plugin-stub.sh` asserts the zero-core-diff requirement.

## License

By contributing you agree your work is licensed AGPL-3.0-or-later.
