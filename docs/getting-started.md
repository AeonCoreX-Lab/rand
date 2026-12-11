# Getting Started with rand

`rand` is seeded randomness for XPhage: choice, shuffle, sample, weighted
picks, random strings and UUID-shaped ids, all deterministic from a seed.
The generator is the stdlib `math` module's `Rng` (splitmix64, explicit
state) — this package adds the layer programs reach for on top of it.

> **Not cryptographic.** Everything here is determined by the seed. Never
> use it for tokens, passwords, keys or anything an attacker benefits from
> predicting. See the README for the full warning.

## Install

```sh
xpm add rand
```

Requires XPhage 0.1.0 or later. Then link it:

```xphage
~link "rand"
```

## Seed, then draw

```xphage
~link "rand"

pulse main() {
    shadow rng = rand_new(42)
    beam f"die roll: {rand_int(rng, 1, 6)}"
    beam f"coin: {rand_coin(rng)}"
    beam f"float: {rand_float(rng)}"
}
```

Run it twice: identical output. Change the seed and the whole stream
moves. That reproducibility is the feature — pin a seed in a test, a
fixture or a game level and every machine agrees on the values.

Three ways to seed:

```xphage
shadow a = rand_new(42)                    // int seed (negatives wrap)
shadow b = rand_new_u64(18446744073709551615u64)  // full u64 range
shadow c = rand_new_from_str("level-3")    // named stream, FNV-1a seeded
```

There is no hidden global generator and no clock seeding. If you want a
different stream each run, seed from something that changes — a timestamp
from the stdlib `os` module, say — and make that choice visible in code.

## Numbers

```xphage
shadow rng = rand_new(7)
atom damage = rand_int(rng, 5, 15)          // inclusive both ends, unbiased
atom speed = rand_float_range(rng, 0.5, 1.5)
atom crit = rand_chance(rng, 0.25)          // true 25% of the time
atom spread = rand_gaussian(rng, 0.0, 1.0)  // normal, mean 0, stddev 1
```

`rand_int` panics if `lo > hi` (a programming error, like the stdlib).
When the size comes from data, use the `Option`-returning forms:

```xphage
probe rand_below(rng, items.len()) {
    diverge Option.Some(index) -> { beam f"picked index {index}" }
    diverge Option.None -> { beam "nothing to pick from" }
}
```

## Choosing and shuffling

```xphage
shadow colours: Vec<str> = spawn Vec<str> { }
colours.push("red"); colours.push("green"); colours.push("blue"); colours.push("gold")

probe rand_choice(rng, colours) {
    diverge Option.Some(colour) -> { beam f"chosen: {colour}" }
    diverge Option.None -> { beam "empty" }
}

atom shuffled = rand_shuffled(rng, colours)  // copy; `colours` unchanged
atom hand = rand_sample(rng, colours, 2)     // 2 distinct, random order
```

`rand_choice`, `rand_shuffled` and `rand_sample` are generic: they work
for `Vec<int>`, `Vec<str>`, `Vec<YourForge>`, …

Weighted picks (loot tables, rarity tiers):

```xphage
shadow weights: Vec<int> = spawn Vec<int> { }
weights.push(70); weights.push(25); weights.push(5)   // common, rare, epic
probe rand_weighted_index(rng, weights) {
    diverge Option.Some(tier) -> { beam f"tier {tier}" }
    diverge Option.None -> { beam "no positive weights" }
}
```

## Text and ids

```xphage
beam rand_alphanumeric(rng, 8)    // e.g. a short fixture code
beam rand_hex(rng, 16)
beam rand_uuid(rng)               // version-4-shaped, seed-determined
beam rand_string(rng, 6, "ABCDEF0123456789")
```

`rand_uuid` sets the version-4 and variant bits, so it parses anywhere a
UUID is expected — but it is reproducible from the seed, which is exactly
why it must not be used where unguessability matters.

## Mixing with the stdlib

The generator type is the stdlib `Rng`, so stdlib pulses work on the same
stream:

```xphage
shadow rng = rand_new(42)
atom a = rand_int(rng, 1, 100)
atom b = rng_int(rng, 1, 100)     // stdlib pulse, same stream
```

## Where next

- [API Reference](api.md) — every pulse, grouped by module.
- `examples/basic.xp` in the repository — a complete single-file program.
- `examples/modular/` — game logic in `.xh`, execution in `.xp0`.
