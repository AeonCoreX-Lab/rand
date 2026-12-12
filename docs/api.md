# rand API Reference

Link with `~link "rand"`; XPM merges every `src/*.xh`, so all modules
below arrive together. The generator type is the stdlib `Rng`
(splitmix64, explicit state): pass it as `mut_ref` — in practice, keep it
in a `shadow` binding and pass it to each draw. Same seed → same stream
on every backend, forever.

**Not cryptographic.** See the README warning before using any of this
near a secret.

## Generator and numeric draws (`src/generator.xh`)

| Pulse | Signature | Notes |
|---|---|---|
| `rand_new` | `(seed: int) -> Rng` | Negative seeds wrap into the u64 state space. |
| `rand_new_u64` | `(seed: u64) -> Rng` | Full-range seed. |
| `rand_new_from_str` | `(seed_text: str) -> Rng` | FNV-1a 64 over the bytes; same text → same stream. A seeding hash, not a password hash. |
| `rand_next_u64` | `(r: mut_ref Rng) -> u64` | Raw 64-bit draw. |
| `rand_int` | `(r: mut_ref Rng, lo: int, hi: int) -> int` | Uniform in `[lo, hi]`, inclusive, unbiased. **Panics when `lo > hi`.** |
| `rand_below` | `(r: mut_ref Rng, n: int) -> Option<int>` | Uniform in `[0, n)`; `None` when `n <= 0`. |
| `rand_float` | `(r: mut_ref Rng) -> float` | Uniform in `[0.0, 1.0)`. |
| `rand_float_range` | `(r: mut_ref Rng, lo: float, hi: float) -> float` | Uniform in `[lo, hi)`. |
| `rand_bool` | `(r: mut_ref Rng) -> bool` | Fair coin as a bool. |
| `rand_chance` | `(r: mut_ref Rng, p: float) -> bool` | True with probability `p`. `p <= 0` always false, `p >= 1` always true (neither consumes a draw). |
| `rand_gaussian` | `(r: mut_ref Rng, mean: float, std: float) -> float` | Normal draw (Box–Muller via the stdlib). |

## Choice, shuffle, sample (`src/choice.xh`)

Generic over the element type. Inputs are never mutated; shuffling and
sampling return new `Vec`s.

| Pulse | Signature | Notes |
|---|---|---|
| `rand_choice<T>` | `(r: mut_ref Rng, items: ref Vec<T>) -> Option<T>` | Uniform element; `None` for an empty Vec. |
| `rand_shuffled<T>` | `(r: mut_ref Rng, items: ref Vec<T>) -> Vec<T>` | Fisher–Yates shuffled copy; input unchanged. |
| `rand_sample<T>` | `(r: mut_ref Rng, items: ref Vec<T>, count: int) -> Vec<T>` | `count` distinct elements in random order. `count <= 0` → empty; over-large → whole input shuffled. |
| `rand_weighted_index` | `(r: mut_ref Rng, weights: ref Vec<int>) -> Option<int>` | Index picked with probability proportional to its (non-negative) weight; zero weights never win; `None` when empty or all weights `<= 0`. |

## Text and ids (`src/text.xh`)

| Pulse | Signature | Notes |
|---|---|---|
| `rand_string` | `(r: mut_ref Rng, length: int, alphabet: str) -> str` | Each character uniform from `alphabet` (bytewise; pass ASCII). `length <= 0` or empty alphabet → `""`. |
| `rand_alphanumeric` | `(r: mut_ref Rng, length: int) -> str` | `[a-zA-Z0-9]`. |
| `rand_alpha` | `(r: mut_ref Rng, length: int) -> str` | `[a-zA-Z]`. |
| `rand_digits` | `(r: mut_ref Rng, length: int) -> str` | `[0-9]`. |
| `rand_hex` | `(r: mut_ref Rng, digits: int) -> str` | Lowercase hex digits. |
| `rand_uuid` | `(r: mut_ref Rng) -> str` | 8-4-4-4-12 lowercase hex, version-4 and variant bits set. Seed-determined: **not** unguessable. |

## Surface extras (`src/lib.xh`)

| Pulse | Signature | Notes |
|---|---|---|
| `rand_dice` | `(r: mut_ref Rng, sides: int) -> Option<int>` | Uniform in `[1, sides]`; `None` when `sides <= 0`. |
| `rand_coin` | `(r: mut_ref Rng) -> str` | `"heads"` or `"tails"`, fairly. |

## New in 0.1.1

- `rand_between` — see the source comments in `src/lib.xh` for the exact signature and semantics. Requires XPhage 0.1.1.
