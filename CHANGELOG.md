# Changelog

All notable changes to `rand` are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versioning follows [Semantic Versioning](https://semver.org/) — see
[RELEASING.md](RELEASING.md) for how a release is cut. This package
versions independently of other AeonCoreX-Lab packages.

**How this file is used:** entries go under `[Unreleased]` *as the work
happens* — in the same commit or PR as the change, not reconstructed
afterward. At release time `scripts/cut-release.sh` moves `[Unreleased]`'s
content under the new version heading and generates the GitHub release
body from it. An empty `[Unreleased]` at release time fails the release
preflight, so keep it current.

Group entries under `Added`, `Changed`, `Fixed`, `Removed`, or `Security`
(omit sections that don't apply). A `Known gaps` section may follow when a
release ships with limitations worth stating plainly.

## [Unreleased]

## [0.1.1] - 2026-12-12

### Added

- New helpers in 0.1.1: `rand_between` and companions (see API docs),
  verified with the current XPhage 0.1.1 compiler.
- CI and release workflows now use the official
  `xphage-lang/setup-xphage@v1` GitHub Action.
- This release is published to Spore with an Ed25519 signature
  (signed publish); consumers verify it before download.


## [0.1.0] - 2026-12-11

The first release of `rand`, seeded randomness for the
[XPhage](https://github.com/xphage-lang/XPhage) programming language,
published by AeonCoreX-Lab. It builds on the standard library `math`
module's `Rng` (splitmix64, explicit state) and adds the layer programs
reach for: choice, shuffle, sample, weighted picks, random strings and
UUID-shaped ids — all deterministic from a seed, on every backend.

### Added

- Generators: `rand_new` (int seed), `rand_new_u64`, and
  `rand_new_from_str` for named reproducible streams. The state type stays
  the stdlib `Rng`, so `rng_*` and `rand_*` mix on one stream.
- Numeric draws: inclusive unbiased `rand_int`, `Option`-returning
  `rand_below`, `rand_float`, `rand_float_range`, `rand_bool`,
  `rand_chance`, `rand_gaussian`, `rand_next_u64`.
- Generic `rand_choice`, `rand_shuffled` (Fisher-Yates, input unchanged)
  and `rand_sample` (no duplicates, never panics), plus
  `rand_weighted_index` for loot-table style picks.
- Text: `rand_string` over a caller alphabet, `rand_alphanumeric`,
  `rand_alpha`, `rand_digits`, `rand_hex`, and `rand_uuid` with
  version-4/variant bits set.
- `rand_dice` and `rand_coin`.
- Tri-modular layout: pure-logic `.xh` modules (`generator`, `choice`,
  `text`, `lib`), a beginner single-file `.xp` example, and a split
  `.xh` + `.xp0` modular example.
- Value-checked deterministic test suite pinning exact seed sequences, so
  a seed's stream can never silently change.
- Documentation: README, `docs/getting-started.md`, `docs/api.md`, wired
  into the manifest `[docs]` section for the Spore package page.

### Known gaps

- **Not cryptographic.** splitmix64 output is predictable from the seed;
  nothing here is safe for tokens, passwords or keys. XPhage v0.1.0 has no
  CSPRNG yet (the stdlib `crypt` module is declared-only).
- No clock/OS seeding helper: seed from something that changes in your own
  code if you want a fresh stream each run.
- CI runs on Linux (x86_64 + ARM64) and macOS arm64; Windows is not yet
  covered by CI for this package.
