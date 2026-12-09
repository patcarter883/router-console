# Agent Readiness Report: router-console

Generated 2026-12-08. Second pass after implementing the top-5 improvements
(see "Improvements landed" at the end).

## Summary
- **Features present: 26 / 74** (was 17 / 74)
- **Strongest pillar: Feedback Loops (8 / 16, 50%)** — test surface, two-OS CI,
  and now a formatter, linter, and warnings-as-errors gate.
- **Weakest pillar: Build & Dev Environment (3 / 12, 25%)** — build/setup/CI are
  solid, but there is no dependency lockfile, tool pinning file, or build cache.

Density by pillar: Feedback Loops 50% > Agent Instructions 33% ≈ Workflows 33% >
Policy 31% > Build & Dev 25%.

This is a young, single-maintainer, purpose-built Qt/C++ project. The high-value pillars
(instructions, tests, build, CI) are deliberately covered; the automation and governance
pillars are almost entirely unaddressed. The biggest concrete gaps for an autonomous agent
are: no formatter/linter to self-check style against, no changelog/ADR conventions, and no
`CONTRIBUTING.md` codifying the commit/PR process that the git history already implies.

---

## Pillar 1 · Agent Instructions (6 / 18)

✓ **Agent instruction file** — `AGENTS.md` at root: read order, 9 hard rules (dev-target
  safety, C++20/Qt6 stack, protocol boundary, comment policy, thread-safety, VM handling,
  verify-before-claim), build command, milestone order.
✓ **README with build/run/test** — `README.md` has the `cmake -B build` / `cmake --build`
  commands and explains `ctest` + dev-VM skip behaviour.
✓ **Architecture documentation** — `docs/` holds design docs that explain structure and why:
  `ubus-rpcd-read-surface.md`, `plugins.md`, `mdi-shell.md`, `winbox4-reference.md`,
  `windows-build.md`, `traffic-history.md`, plus `PROJECT.md` scope/decision history.
  (No single `ARCHITECTURE.md`, but the overview is organically present.)
✓ **API documentation** — `docs/ubus-rpcd-read-surface.md` (483 lines) is the typed protocol
  reference the whole app is constrained to; `docs/plugins.md` documents the plugin manifest.
✓ **Documentation site or directory** — `docs/` with 51 files including `docs/evidence/`
  screenshots per milestone.
✓ **Contributing guide** — `CONTRIBUTING.md` covers build/test commands, the
  `ctest -LE vm-boot` rule, `.clang-format`/`.clang-tidy`/`make check`, the `mNN:` commit
  convention, SPDX headers, and the plugin contract.
✗ **AI IDE configuration** — no `.cursor/rules/`, `.cursorrules`, `.github/copilot-instructions.md`,
  or `.claude/settings.json`.
✗ **Multi-model support** — only `AGENTS.md`; no second agent-config format in the repo.
✗ **Agent skills or capabilities** — no `.claude/skills/`, `.factory/skills/`, or `skill.md` files.
✗ **Tool server configuration** — no `.mcp.json` / MCP manifest.
✗ **Agent prompt library** — no `prompts/` or `.github/prompts/`.
✗ **Component-level agent guidance** — only the root `AGENTS.md`; no per-directory
  (`src/AGENTS.md`, `plugins/AGENTS.md`, `tests/AGENTS.md`).
✗ **Inline code documentation** — comments are intentionally minimal per `AGENTS.md` rule 5;
  no `///`/doc-comment convention exists.
✗ **Runnable examples** — no `examples/` directory (the `plugins/hello` stub is a fixture,
  not a documented example).
✗ **Changelog** (partially) — `CHANGELOG.md` now exists and is git-cliff-generated, but it has
  no tagged releases yet, so it is a skeleton; counted as *missing* for the "history of
  released changes" sense.
✗ **Environment variable documentation** — `RC_TEST_HOST`, `RC_PLUGIN_DIR`, `RC_PAINT_STATS`
  exist in code/CMake but are not tabulated anywhere; no `.env.example`.
✗ **Decision records** — no `doc/adr/` or numbered decision files; decisions are prose in
  `PROJECT.md`.
✗ **Module-level READMEs** — `src/`, `plugins/*`, `tests/` have no READMEs.

---

## Pillar 2 · Feedback Loops (8 / 16)

✓ **Linter** — `.clang-tidy` (bugprone-*, clang-analyzer-*, cppcoreguidelines owning-memory,
  modernize-use-nullptr/override/emplace, performance-*, key readability checks); `make tidy`.
✓ **Formatter** — `.clang-format` tuned to the existing Qt style; `make format FILES=…`.
✓ **Unit tests** — ~23 C++ test executables under `tests/` (codecs, models, geometry, math),
  wired through `tests/CMakeLists.txt`.
✓ **Integration tests** — VM-backed suites: `connect-smoke`, `interfaces-traffic`,
  `uci-*-staged`, `firewall-nat-staged`, `plugin-data-*`, `tools-*`, `routing-*`, `m12-*`,
  `m16-*-live`, `m17-aim-live`, all with `SKIP_RETURN_CODE 3`.
✓ **Type checking** — statically typed C++20 throughout (stdlib + typed protocol structs; no
  `nlohmann::json` above the protocol boundary per `AGENTS.md`).
✓ **CI pipeline** — `.github/workflows/ci.yml`: Linux (GCC+Ninja) and Windows (MSVC+Ninja)
  legs on Qt 6.8.3, runs `ctest -LE vm-boot`, uploads artifacts.
✓ **Test run documentation** — README, `CONTRIBUTING.md`, and `AGENTS.md` (the
  `ctest -LE vm-boot` rule and why `vm-boot` must stay isolated).
✓ **Warnings-as-errors** — `-DRC_WERROR=ON` adds `-Wall -Wextra -Wpedantic -Werror`
  (`/W4 /WX` on MSVC); `make check` runs it. Tree builds clean under it.
✗ **Pre-commit hooks** — no `.pre-commit-config.yaml`, `.husky/`, or `lefthook.yml`.
✗ **End-to-end tests** — no Playwright/Cypress-style harness; UI checks are screenshot
  scripts (`m17-shot.sh`, `m16_graph_ui.sh`), not an E2E suite.
✗ **Test coverage measurement** — no gcov/codecov/`--coverage` anywhere.
✗ **Fast CI feedback** — no documented CI duration, no test splitting; two matrix legs only.
✗ **Config/schema validation** — no `yamllint`/`actionlint`/JSON-schema validation — notable
  since the app validates plugin `plugin.json` and UCI at runtime but not the repo's own
  configs in CI.
✗ **Snapshot / golden-file tests** — no `__snapshots__/`, `.snap`, or `testdata/` golden files.
✗ **Benchmark suite** — no `bench/`; there is a `RC_PAINT_STATS` knob but no benchmark suite.
✗ **Spell/typo checking** — no `codespell`/`cspell`/`typos` config.

---

## Pillar 3 · Workflows & Automation (5 / 15)

✓ **Dependency update automation** — `.github/dependabot.yml` for GitHub Actions (weekly).
✓ **Task runner** — `Makefile` with `configure/build/test/test-all/format/tidy/check/vm/`
  `changelog/clean` targets; `make help` lists them.
✓ **CI concurrency control** — `concurrency: group: ci-${{ github.ref }}` +
  `cancel-in-progress: true`.
✓ **Automated release notes** — `cliff.toml` (git-cliff) + `make changelog` generate
  `CHANGELOG.md` from the `mNN:` commit history.
✓ **Multi-platform CI** — `matrix.include` with `ubuntu-latest` (GCC) and `windows-latest`
  (MSVC).
✗ **Issue templates** — no `.github/ISSUE_TEMPLATE/`.
✗ **PR template** — no `.github/pull_request_template.md`.
✗ **Release automation** — CI builds and uploads artifacts on every push, but no tag/release
  workflow (`release-please`, GoReleaser, semantic-release).
✗ **Branch protection** — no required-status-check or merge-queue signals in the repo.
✗ **Merge automation** — no `merge_group`, Mergify, or auto-merge config.
✗ **Structured change tracking** — commit subjects are conventional (`mNN: …`) and
  `CONTRIBUTING.md` documents them, but there is no `commitlint`/`.changeset/` enforcement.
✗ **Stale issue/PR management** — no stale bot.
✗ **Label automation** — no `.github/labeler.yml` or label-sync.
✗ **Deployment automation** — artifacts are produced but not deployed anywhere automatically.
✗ **Automated code review checks** — no CODEOWNERS, Danger, or required-review config.

---

## Pillar 4 · Policy & Governance (4 / 13)

✓ **Comprehensive .gitignore** — covers build output, CMake, IDE/clangd, `.vm/`, agent
  artifacts (`.openhands/`, `.agents/`, `.dirigent/`), `.env*`, OS noise.
✓ **License** — `LICENSE` is full AGPL-3.0; SPDX header convention documented in
  `docs/spdx-headers.md` and applied to first-party sources.
✓ **AI usage policy** — `AGENTS.md` hard rules define agent boundaries (never touch live
  routers, protocol surface only, structured output, thread-safety, VM ownership). This is a
  meaningful policy, not boilerplate.
✓ **Git attributes** — `.gitattributes` sets `text=auto eol=lf`, per-type LF rules, CRLF for
  Windows scripts, binary markers, and `export-ignore` for `build/`, `.vm/`.
✗ **Code ownership** — no `CODEOWNERS`.
✗ **Security policy** — no `SECURITY.md`.
✗ **Code of conduct** — no `CODE_OF_CONDUCT.md`.
✗ **Secrets management** — no `${{ secrets.* }}` in CI (none needed) and no `.env.example`;
  dev-VM `root/root` creds are hardcoded in test commands (throwaway lab VM, but no
  documented secret-handling convention).
✗ **Security scanning** — no CodeQL, Snyk, Trivy. Dependabot is present for Actions version
  bumps but not as a vulnerability scanner.
✗ **Contributor agreement** — no DCO/CLA. The `.gitignore` now ignores `.cache/`, so the
  earlier `.cache/clangd` false positive is moot.
✗ **Governance model** — no `GOVERNANCE.md` / `MAINTAINERS.md`.
✗ **CI workflow validation** — CI does not lint its own workflow (`actionlint` absent).
✗ **Environment separation** — single dev VM; `RC_TEST_HOST` override exists but there are no
  distinct dev/test/prod configs.

---

## Pillar 5 · Build & Dev Environment (3 / 12)

✓ **Single-command build** — `cmake -B build -DCMAKE_BUILD_TYPE=Release` then
  `cmake --build build` (or `make build`), documented in README, CONTRIBUTING, and `AGENTS.md`.
✓ **Single-command dev setup** — `scripts/dev-vm.sh` (or `make vm`) bootstraps the OpenWrt dev
  VM, documented in `docs/dev-vm-recipe.md`.
✓ **Cross-platform support** — CI matrix proves Linux + Windows builds; `docs/windows-build.md`
  records the MSVC toolchain decision.
✗ **Dependency lockfile** — CMake/Qt; no lockfile. Qt is pinned to `6.8.3` only via a CI
  `env:` variable.
✗ **Dev container** — no `.devcontainer/devcontainer.json`.
✗ **Containerized services** — dev target is a QEMU VM, not Docker; no `Dockerfile`/compose.
✗ **Reproducible environment** — no `flake.nix`/`shell.nix`/`devbox.json`.
✗ **Tool version pinning** — no `.tool-versions`/`mise.toml`; Qt version lives only in
  `ci.yml`'s `env:` block.
✗ **Monorepo orchestration** — not a monorepo.
✗ **Build caching** — no `ccache`/`sccache`; the CI `cache: true` is Qt install-action's
  package cache, not a build cache.
✗ **Cloud dev environment** — no Codespaces/Gitpod config.
✗ **Package manager configuration** — none (and none needed for a system-Qt CMake build).

---

## Improvements landed in this pass

1. **`.clang-format` + `.clang-tidy` + `-DRC_WERROR=ON`** — new `rc-warnings` CMake interface
   (`-Wall -Wextra -Wpedantic`, MSVC `/W4`) promoted to errors by the option; `make check`
   runs it. Fixed the one real warning (`statusName` missing `CertificateRequired`) and two
   `nodiscard` ignores / a dead variable in tests. Clean build verified in both modes.
2. **`CONTRIBUTING.md`** — documents `mNN:` commits, `ctest -LE vm-boot`, SPDX headers,
   the plugin contract, the style tools, and the license.
3. **`.gitattributes` + broader `.gitignore`** — LF normalisation, binary/CRLF rules,
   `.cache/`, `.openhands/`, `.agents/`, `.env*`, dist/.
4. **`Makefile`** — `configure/build/test/test-all/vm/test-vm-vboot/format/tidy/check/`
   `changelog/clean`, with `make help`; `make format` takes explicit `FILES=` so it never
   reformats an untouched legacy file.
5. **`CHANGELOG.md` + `cliff.toml` + `.github/dependabot.yml`** — git-cliff release-note
   generation (`make changelog`) and weekly Actions dependency updates.

Verified: `cmake -DRC_WERROR=ON` builds clean; `ctest -LE vm-boot` passes 37/38 (the one
failure, `plugin-stub`, is its by-design "clean tree" assertion and passes once the working
tree has no uncommitted core edits). `dependabot.yml`, `cliff.toml`, `.clang-format` parse
cleanly.

## Remaining highest-value gaps

- **Policy & Governance**: `SECURITY.md`, `CODEOWNERS`, `CODE_OF_CONDUCT.md`,
  `GOVERNANCE.md`, CodeQL/Trivy scanning, `actionlint` for the CI config.
- **Feedback Loops**: test coverage, a pre-commit hook that runs `make check`/`tidy`, and a
  `codespell`/`typos` typo gate.
- **Build & Dev**: tool-version pinning (`CMakePresets.json` or `.tool-versions`) and a
  `ccache`/`sccache` build cache to speed agent iteration.
- **Agent Instructions**: a `docs/` env-var table and package-level `AGENTS.md` files.

