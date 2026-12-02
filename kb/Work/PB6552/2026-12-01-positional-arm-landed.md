# PB6552 — the positional arm is landed; the locale arm waits (wave 20262252 group A)

**Landed.** `WeightedKeyOrder` builds one 256-entry weight table at construction for every positional order: native
ordinal, or a sequence compared by the standard comparison (`CobolCollation.UsesStandardComparison`), with or without a
CODE-SET clause. Each entry is the channel byte decoded alone by `FileCharacterSet.FromChannel` (the one decoding rule,
not a second copy of it), then its code (ordinal) or the sequence's `Weight`. `Compare` and `ComparePrefix` walk the two
byte spans through the table. After the common positions, a shorter key is below a longer one it begins under ordinal,
and under a declared sequence it compares as padded with spaces (§2023:8.8.4.2.7 GR2), which is what
`LiteralPhraseCollation.Compare` does. So the order is unchanged and a comparison allocates nothing (before: two strings
per comparison, about 48 per depth-3 lookup). `WeightedKeyOrderPositionalTests` checks 4000 random pairs and their
prefixes per order against the decoded rule on strings, and measures zero bytes allocated over 2000 comparisons.

**Still open: the LOCALE-BASED arm.** A locale sequence (§2023:8.8.4.2.11) is not compared position by position, so it has
no per-byte weight. Its `CompareByKeys` looks each operand up in the collator's `CollationKeyCache`, which is keyed by
string, so each comparison still decodes both keys to strings. The two steps the note's target names for it go together:

- a prepared probe: `IKeyOrder` gains a step that decodes the probe once when `KeySearch.KeyProbe` is built, threaded
  through `CompositeKeyOrder` (key part) and `HoldingsKeyOrder`;
- a span-keyed lookup in `CollationKeyCache` (an alternate lookup over `ReadOnlySpan<char>`), so a stored key is decoded
  into a stack buffer instead of a string.

The second one changes the collation subsystem's cache (`src/WiseOwl.Cobol.Runtime/Collation/Cache/`), outside this
runtime I/O group's files, so it is planned as its own wave with this note.
