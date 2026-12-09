# Changelog

All notable changes to router-console are recorded here. Entries are grouped by
milestone (`mNN`) in the order they landed. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); the project adheres to
the milestone numbering described in `PROJECT.md`, not semantic versioning yet.

Commit subjects feed this file via `git-cliff` (`cliff.toml`): `make changelog`
regenerates it from history. Add entries by hand only to annotate a release
header; the body is generated.

## [Unreleased]

### Changed
- Discovered routers are now usable to connect: each row in the connect
  window's auto-discovery list has a Connect button and double-click handler
  that start the ubus login with the discovered address:port, instead of only
  copying the text into the Host field.
- Adopted `.clang-format` / `.clang-tidy` and a `-DRC_WERROR=ON` warnings-as-
  errors build (`make check`); fixed the one real warning (missing
  `CertificateRequired` case in `statusName`) and two test nits.
- Added `Makefile` task runner, `CONTRIBUTING.md`, `.gitattributes`, and an
  expanded `.gitignore`; added Dependabot for GitHub Actions.

### Added
- `m17` — modemaim site map and antenna-aim rose with peak-hold and manual marks.
- `m16` — persistent per-interface traffic history with decimated ranges
  (1 s / 1 min / 5 min / 24 h).
- `m15` — MDI shell: cascade/tile/clamp geometry and QSettings persistence.
- `m14` — command-at-a-time terminal over rpcd file exec.
- `m13` — routing views: routes, OSPF, BGP, and staged FRR config.
- `m12` — daily-driver trio: log viewer, DHCP leases, config backup/restore.
- `m11` — firewall rules + NAT staged editing.
- `m1`–`m9` — connect/discovery, live interface graphs, UCI staged editing,
  tool windows (ping, traceroute, port scan, torch, files, SQM), and the plugin
  mechanism with the three custom app views.
