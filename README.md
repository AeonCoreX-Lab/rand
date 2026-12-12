# rand

Seeded randomness for the [XPhage](https://github.com/xphage-lang/XPhage)
programming language, published by [AeonCoreX-Lab](https://github.com/AeonCoreX-Lab)
on the [Spore](https://xphage-lang.github.io/Spore) registry.

The standard library's `math` module provides the generator itself (`Rng`,
splitmix64, explicit state) and the primitive draws. This package is the
layer programs actually reach for on top of it — choice, shuffle, sample,
weighted picks, random strings, UUID-shaped ids, chance rolls — all
deterministic from a seed:

```xphage
~link "rand"

pulse main() {
    shadow rng = rand_new(42)
    beam f"die roll: {rand_int(rng, 1, 6)}"     // same every run
    beam f"fixture id: {rand_uuid(rng)}"        // reproducible
}
```

Same seed, same stream, on every backend, forever. That reproducibility is
the point: tests, fixtures, game worlds and simulations can pin a seed and
get identical values in CI, on a laptop, and in production.

## Install

```sh
xpm add rand
```

Then `~link "rand"` in your program. Requires XPhage 0.1.0 or later.
No dependencies beyond the standard library (`math`, `string`, `core`).

## What you get

- **Generators** — `rand_new(seed)` from an `int`, `rand_new_u64(seed)`, and
  `rand_new_from_str("level-3")` for named, reproducible streams (FNV-1a
  seeding). The state type stays the stdlib `Rng`, so `rng_*` and `rand_*`
  pulses mix freely on one stream.
- **Numeric draws** — `rand_int(r, lo, hi)` inclusive and unbiased,
  `rand_below(r, n)` returning `Option` for data-driven sizes,
  `rand_float`, `rand_float_range`, `rand_bool`, `rand_chance(r, p)`,
  `rand_gaussian`, `rand_next_u64`.
- **Choice and ordering** — generic `rand_choice(r, items)`,
  `rand_shuffled(r, items)` (Fisher–Yates, input unchanged),
  `rand_sample(r, items, count)` without duplicates, and
  `rand_weighted_index(r, weights)` for loot tables and the like.
- **Text** — `rand_string(r, length, alphabet)`, `rand_alphanumeric`,
  `rand_alpha`, `rand_digits`, `rand_hex`, and `rand_uuid(r)`: a
  version-4-shaped UUID (version/variant bits set) that parses anywhere a
  UUID is expected.
- **Small joys** — `rand_dice(r, sides)` and `rand_coin(r)`.

Full reference: [docs/api.md](docs/api.md). Guided tour:
[docs/getting-started.md](docs/getting-started.md).

## Not cryptographic — read this

splitmix64 is a fast, well-distributed **non-cryptographic** generator.
Anyone who sees outputs can work back to the state, and every value here is
fully determined by the seed. **Never** use this package for tokens,
passwords, keys, session ids, or anything an attacker benefits from
predicting. The stdlib `crypt` module is declared-only in XPhage v0.1.0, so
the language has no CSPRNG yet; when it lands, security-sensitive code must
use it instead. Deterministic-by-seed is a feature for tests and games, and
a fatal flaw for secrets.

Other honest notes:

- `rand_int` panics when `lo > hi`, like the stdlib `rng_int` — a
  programming error, not a runtime condition. Data-driven sizes should use
  `rand_below` / `rand_dice`, which return `None` instead.
- `rand_choice` on an empty `Vec` is `None`; `rand_sample` never duplicates
  and never panics (over-large counts yield the whole input shuffled).
- There is no hidden global generator and no clock seeding: if you want a
  different stream each run, seed from something that changes (a timestamp
  via the stdlib `os` module, user input, …) and say so in your code.

## Layer separation: how this package is built

XPhage has two architectures by design, and this package uses both.

**Beginner on-ramp (`.xp`).** A single file holds everything.
[examples/basic.xp](examples/basic.xp) is the whole program — link the
package, seed a generator, draw values. Start here.

**Tri-modular architecture (`.xh` / `.xui` / `.xp0`).** As a project grows,
code separates by layer:

| Layer | Extension | Holds | In this package |
|---|---|---|---|
| Logic | `.xh` | declarations, forges, pure pulses — no entry point, no execution | `src/generator.xh`, `src/choice.xh`, `src/text.xh`, `src/lib.xh` |
| UI | `.xui` | Fusion UI components | not used — this package has no UI (Fusion UI is on the XPhage roadmap) |
| Execution | `.xp0` | the entry point and I/O | [examples/modular/main.xp0](examples/modular/main.xp0) |

The package itself is pure logic layer: four `.xh` modules, each with one
job — generator/numeric draws, choice/shuffle/sample, text/ids, and the
surface in `lib.xh` (merged last). XPM merges every `src/*.xh` of a
dependency, so consumers get all four from the single `~link "rand"`.
Because the generator is explicit state passed to every pulse, the logic
layer is testable with pinned seeds and no program around it — the test
suite pins exact sequences (for example `rand_uuid` at seed 42) so a seed's
stream can never silently change.

[examples/modular/](examples/modular/) shows the split in a consumer
program: `dice.xh` holds the game rules, `main.xp0` owns the generator's
lifetime and the printing. The same program as one `.xp` file is
`examples/basic.xp` — same language, two architectures, chosen by project
size rather than by capability.

## Tests

```sh
sh tests/run_tests.sh
```

Needs an XPhage compiler (`$XPHAGE_BIN` or `xphage` on `PATH`, with
`$XPHAGE_HOME` pointing at a tree containing `library/`). Everything is
deterministic and offline: pinned seed sequences, range invariants over
thousands of draws, shuffle/sample/weighted behaviour, UUID shape, plus
both examples compiled and run.

## Versioning and releases

This package versions independently of other AeonCoreX-Lab packages.
`VERSION` is the source of truth, `CHANGELOG.md` follows Keep a Changelog,
and pushing a `v<version>` tag runs the release workflow (preflight against
`VERSION` + changelog, source archive, `SHA256SUMS`, GitHub Release, then a
changelog-bump commit). See [RELEASING.md](RELEASING.md).

## License

AGPL-3.0. See [LICENSE](LICENSE).

Version 0.1.1 adds `rand_between` (see `docs/`), requires XPhage 0.1.1, is signed on Spore (Ed25519), and its CI uses the official `xphage-lang/setup-xphage@v1` action.
