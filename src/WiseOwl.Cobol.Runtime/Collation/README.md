# The Wise Owl COBOL collation subsystem — `WiseOwl.Cobol.Runtime/Collation/`

> **Conformance statement (owner decision Q4, verbatim and never reworded):**
> *"Implements collation behavior consistent with ISO/IEC 14651 through derived tables and CLDR/UCA data."*
>
> ⚖ **Legal posture.** No ISO/IEC 14651 text, table or template is embedded, quoted or read anywhere in this
> subsystem or its generator. Every weight derives from Unicode data (the CLDR root collation, the DUCETs of three UCA versions and the Unicode
> Character Database, redistributed under the Unicode License — `data/unicode/LICENSE-UNICODE.txt`); ISO/IEC 14651's
> Common Template Table is kept synchronized by its editors with the same Unicode data, which is why a table
> derived from CLDR/UCA behaves consistently with it.

This directory is the multi-level (culturally correct) ordering of text that COBOL reaches through a locale-based
program collating sequence (`ALPHABET … IS LOCALE`), through `FUNCTION STANDARD-COMPARE` with the `ORDER TABLE`
clause, and through every consumer of a collating sequence (relation conditions, `SORT`/`MERGE`, indexed-file
keys, `MAX`/`MIN`, `HIGH-VALUE`/`LOW-VALUE`, `ORD`/`CHAR`). Everything COBOL-specific (trailing-space truncation,
the `EC-…` conditions, the `CobolCollation` carrier the compiler emits) lives *outside* this directory, in the
runtime's COBOL layer; what is here is a self-contained, language-neutral collation engine.

## 1. Why a derived table and not `System.Globalization.CompareInfo`

.NET's `CompareInfo` is UCA-based (ICU) and orders text well — but its answer depends on **which ICU is present at
run time**: the Windows build's bundled `icu.dll`, a Linux distribution's `libicu`, or (under
`InvariantGlobalization=true`) no ICU at all, in which case comparison silently degrades to ordinal. A compiler
whose INDEXED files must stay in key order for a decade and whose `SORT` must produce the same output on every
host cannot let its collating sequence float with the operating system. This was measured, not assumed: on the
development host (Windows 11, .NET 10) the bundled ICU predates Unicode 16 and leaves U+1ADB / U+10D6A unordered
under `string.Normalize`, so the CLDR conformance test fails there through the host normalizer and passes through
the table's own data (§4).

The derived table gives one order everywhere, versioned (`UcaVersion` = the CLDR/UCA data version, "17.0.0"),
regenerated only deliberately, and it exposes what the standard needs and `CompareOptions` cannot express: the
four ordering **levels** individually (`STANDARD-COMPARE`'s argument-4), the ISO/IEC 14651 default treatment of
punctuation (ignored through level 3, weighted at level 4 — UCA "shifted"), tailoring, and per-character weights
for `ORD`/`CHAR`/`HIGH-VALUE`. `CompareInfo` remains a *cross-check oracle* in the tests
(`CollationEngineTests.Root_AgreesWithTheHostIcuRootCollation_OnACorpus`).

## 2. What is here

| File | Role |
|---|---|
| `CollationElement.cs` | `CollationElement(Primary, Secondary, Tertiary, IsVariable, Case, Quaternary)` — one weight triple with its variable flag, CASE BITS and the tailored level-4 weight (0 on every root element) (`ElementCase` Lower / Mixed / Upper — what `caseFirst` orders by); the enums `CollationStrength` (Primary=1 … Quaternary=4, Identical=5), `AlternateHandling` (NonIgnorable, Shifted), `CaseFirst` (Off, Upper, Lower), `MaxVariable` (Space, Punct, Symbol, Currency). |
| `CollationTable.cs` | The DERIVED table: code point / contraction → element sequence, non-starters (combining classes), canonical decompositions, UTS #10 Table 16 implicit weights (Han, Tangut, Nushu, Khitan, unassigned), Hangul syllable decomposition, and the CLDR **reordering groups** (`ReorderGroups`: space, punct, symbol, currency, digit, then one contiguous primary range per script — what `[reorder]` permutes and `MaxVariable` reads). `CollationTable.Root` loads the embedded `Data/root-collation.bin` once per process. `Lookup(cp)` (first element), `GetElements(cp)` (whole sequence), `WithTailoring(rules)` (a NEW table; the base is immutable), the root → table `PrimaryMap`/`SecondaryMap`/`TertiaryMap` a renumbered tailored table records (`WeightMap`), and the ONE construction step every tailoring goes through (`Rebuild(TailoringPlan)`). |
| `ContractionWalker.cs` | The ONE UTS #10 S2.1 walk: code point decoding, the longest contiguous contraction, then the discontiguous extension over unblocked non-starters (S2.1.1–S2.1.3), consumed marks skipped. It decides which mapping each step takes; two callers read it — the iterator over a built table, and the CLDR builder over the mappings its rules have built so far (`CLDR/README.md` §5). |
| `CollationElementIterator.cs` | The streaming UTS #10 S2 walk: the `ContractionWalker` steps fetched as elements (S2.2) — expansions, Hangul, implicit weights; with `numeric` a maximal run of decimal digits is ONE mapping, a number (lead, significant-digit count, digits). Allocation-free on the common path. |
| `Normalizer.cs` | NFD from the table's own data (canonical decomposition + canonical reordering) — applied only when a text holds a combining mark, or (at Identical strength) any decomposable character. Pooled working arrays; `Compare` takes the span form into a stack buffer, so a comparison allocates nothing. |
| `Collator.cs` | `CollationOptions` (strength, alternate, maxVariable, caseFirst, backwards secondaries, caseLevel, numericOrdering — the UTS #35 settings the engine implements) and the `Collator`: a configured comparison over one table. `Compare` streams level by level (level 1 for both strings; only on a tie level 2; …; level 2 from the END under backwards secondaries); `GetKey` materializes a `CollationKey` (the key cache, `Cache/CollationKeyCache.For(collator)`, sits above it). `Collator.Root` = root table, tertiary, non-ignorable (the CLDR/ICU default). |
| `CollationKey.cs` | The materialized sort key: the weights of each level (`Level(n)`, the case level at `Collator.CaseLevelNumber`; `Primary` for level 1), `CompareTo`, `Equals` / `GetHashCode`. |
| `CollationEngine.cs` | The collator factory: `OrderingAtLevel(table, n)` (the ISO/IEC 14651-style shifted ordering of an ordering table at level n, which STANDARD-COMPARE uses, cached per pair), `For(table, options)`. A locale's collation (`ResolveLocale`, `TryGetOrderingTable`) is `Locale/LocaleCollationResolver.cs`'s. All results are cached and thread-safe. |
| `TailoringRules.cs` | The `.tailor` file format (numeric weights, root scale, the SITE-OVERRIDE layer), loading one; `CollationTable.WithTailoring(rules)` applies them. |
| `Cldr/` (`README.md`) | **The CLDR locale loader**: every CLDR release file (135 locales, embedded), the LDML/JSON parser, the rule-syntax parser, `CldrLocaleLoader.LoadExact` / `ResolveCollation` (parent chain, `-u-` keys) and `CldrTailoringBuilder` — CLDR rules → a tailored table + settings. The primary source of every locale's order. |
| `Cache/` (`README.md`) | **The collation key cache**: a thread-safe per-collator `CollationKeyCache` (LRU / size-based eviction, `CacheConfig`), what SORT/MERGE and the indexed-file key comparison key their values through. |
| `Locale/` | **Locale selection** (`LocaleManager`): the host selects a locale for the run unit by any spelling a LOCALE clause accepts (L1, `LocaleIdentification.Normalize`) and reads the engine's one `ResolvedLocaleCollation` of it — the CLDR collation, the `.tailor` layer, the settings, what is unsupported, whether it is available; lists the CLDR and tailored locales. Every locale spelling is canonicalized by `Globalization/LocaleTag`. `TailoringSearch` finds the `.tailor` file of a tag: disk directories, then embedded resources, then each parent locale. |
| `../Control/CollationRuntime.cs` | Initialization (in the control layer, beside `RunUnit`, its one product caller): `Initialize()` (cheap, every run unit — the cache configuration from the environment), `Warmup(tag)` (eager: tables, CLDR, the default locale), `Status`. |
| `../Unicode/README.md` | The sibling **normalization** subsystem (`UnicodeNormalizer`): the public NFD/NFC surface — NFD IS this engine's table-driven `Normalizer` (one NFD), NFC wraps the host. `../Unicode/Segmentation/README.md`: grapheme cluster segmentation (UAX #29) — and why keys are per text, not per cluster. |
| `Tailoring/*.tailor` | The shipped tailorings: `en-US`, `fr-FR` (root order, header-only), `es-ES` and `es` (Spanish ñ — a site override that a drift test keeps in agreement with the CLDR derivation). |
| `DefaultOrderingTable.cs` | STANDARD-COMPARE's default ordering table of each edition: its name in that edition's text, its UCA version, its table. |
| `Data/root-collation.bin` | The generated table of the CLDR root (deflate; ~228 KB), the base of every locale's order. `Data/root-collation.manifest.json` records the UCA version, the SHA-256 of every input and of the output, statistics, and the Table 16 ranges. |
| `Data/ducet-3.1.1.bin`, `ducet-6.0.0.bin`, `ducet-13.0.0.bin` | The default ordering tables of COBOL 2002, 2014 and 2023 (86, 148 and 192 KB), each the DUCET of the UCA version UTS #10 synchronizes with the ISO/IEC 14651 edition that COBOL edition cites; a manifest beside each. |
| `../../../scripts/collation/generate-collation-table.py` | The generator. `../../../data/unicode/` holds its pinned inputs and `SOURCES.md` their provenance. |

## 3. The derived tables

**Source.** The CLDR root collation (`allkeys_CLDR.txt`, CLDR release-48-2 = UCA 17.0.0) — the DUCET as CLDR
tailors it for its root locale (U+FFFE lowest, U+FFFF highest, and CLDR's grouping of spaces, punctuation,
symbols, currency signs and digits) — plus the UCD 17.0.0 files the algorithm needs (combining classes, canonical
decompositions, `Unified_Ideograph`, block boundaries, assigned ranges). The three default ordering tables come from `allkeys.txt` and
the UCD files of their own versions (`data/unicode/ducet/<version>/`) by the same generator, into the same format. What differs by
version is stated in the generator's `TABLES`: at 3.1.1 the CJK ranges are the named ones of `UnicodeData.txt`, and the Thai and
Lao prevowels are swapped with the character after them (UTS #10 revision 9, S1.2), which the table holds as contractions.

**Derivation.** Every explicit mapping is taken as-is, with ONE transformation: primaries are shifted left by
`PrimaryShift` (4 bits), because the root primaries are dense (adjacent letters differ by 1) and a tailoring must
be able to place a character strictly *between* two of them (Spanish ñ between n and o). Order is preserved
exactly; secondaries and tertiaries carry the source values; the `*` variable marking becomes `IsVariable`.
`Lookup('a')` therefore reports primary `0x23EC0` for the source `0x23EC`. Everything the source file does not
list is computed the way UTS #10 says: Hangul syllables through their conjoining jamo (§2023:3.12 of the Unicode
Standard); Han / Tangut / Nushu / Khitan ideographs and unassigned code points through Table 16's two-element
implicit weights (`[.AAAA.0020.0002][.BBBB.0000.0000]`, with the 17.0 siniform bases FB00–FB03, core Han FB40,
other Han FB80, everything else FBC0 — the ranges are derived from the UCD by the generator and recorded in the
manifest, never hand-maintained). An unpaired surrogate is walked as its own code unit and takes an implicit
weight, so ill-formed text still orders deterministically; `Collator.IsWellFormed` reports it.

**Format** (every `Data/*.bin`, format 4; the reordering groups, each with the last primary the DUCET marks variable, and the decimal-digit runs follow what is listed here): `"CNCT"`, u32 raw length, raw-deflate payload of — u16 format,
u8 primary shift, two length-prefixed UTF-8 strings (UCA version, source tag), the element pool (u16 primary, u16
secondary, u8 tertiary, u8 flags), the single-code-point mappings (u32 cp, u32 pool offset, u8 count; sorted), the
contractions (u8 n, n × u32 cp, u32 offset, u8 count), the non-starters (u32 cp, u8 ccc), the implicit ranges (u32
first, u32 last, u16 base, u32 subtract, u8 kind), the canonical decompositions (u32 cp, u8 n, n × u32 cp — fully
expanded and canonically ordered). Everything little-endian. `CollationTable.Decode` reads it; the manifest's
`outputSha256` pins it.

**Statistics (the CLDR root, 17.0.0):** 38,787 single mappings · 974 contractions (2–3 code points) · 41,724 pooled elements ·
968 non-starters · 23 implicit ranges · 2,081 canonical decompositions · 618 KB raw / 228 KB deflated.

## 4. The comparison

`Collator.Compare(a, b)` is UTS #10 S1–S4, streamed:

1. **Normalize when needed.** If a text holds a non-starter, it is decomposed and canonically reordered with the
   table's own data (`Normalizer`) — never with the host's normalizer, for the reason in §1. At Identical strength a
   text is also normalized when it holds any decomposable character. Otherwise it is walked as-is: the CLDR/UCA
   data is canonically closed, so a precomposed character's explicit elements equal its decomposition's.
2. **Produce collation elements** (`CollationElementIterator` over `ContractionWalker`): decode code points; try the longest contraction
   starting here (contiguously, then extended over unblocked following non-starters — S2.1.1–S2.1.3, with a
   consumed mark skipped when the cursor reaches it); Hangul → jamo; explicit mapping → its elements; anything else
   → implicit weights.
3. **Compare level by level.** Level 1 walks both texts comparing the non-zero primaries (a proper prefix is less;
   the end sorts before every weight); only on a tie is level 2 walked, then 3, then (under Shifted) 4, then — at
   Identical strength — the NFD code point sequences (by code point, not UTF-16 unit). The common
   unequal-at-primary case is one pass and no allocation.

**Alternate handling** (UTS #10 Table 12): under `NonIgnorable` (the CLDR/ICU default) variable elements —
spaces and punctuation, the CLDR `maxVariable=punct` set the source marks with `*` — keep their primaries; under
`Shifted` (the ISO/IEC 14651 default) they are 0 at levels 1–3 and contribute their primary at level 4, a
primary-ignorable element that follows one is dropped everywhere, and every other element takes the maximum weight
at level 4. So `"a-b"` and `"ab"` are equal through level 3 and differ at level 4 under `CollationEngine.OrderingAtLevel(table, 4)`,
while `"a-b" < "ab"` at level 1 under `Root`. **`MaxVariable`** widens or narrows the variable set by reordering
group (`Space`, `Punct` (default), `Symbol`, `Currency`); `Ducet` is the set the DUCET (`allkeys.txt`) marks, which adds the
symbols other than currency signs, so `"a+b"` and `"ab"` are equal through level 3 in a STANDARD-COMPARE ordering too.

**Strength** truncates the levels considered; `Quaternary` under `NonIgnorable` behaves as `Tertiary` on a table
with no tailored quaternary weight (the root; there is no fourth level to weigh) and compares those weights on a
table with some (Japanese `private-kana`'s `<<<<`: Hiragana before Katakana; every element that is not completely
ignorable weighs the common level-4 maximum, the tailored weight raising it, so the POSITION of a difference counts, as
under `Shifted` and in ICU); `Identical` adds the NFD tie-break, giving a total order over canonically inequivalent
texts (what an INDEXED file needs to keep distinct keys distinct).

**`CaseFirst`** (Danish `[caseFirst upper]`): the element's case bits — Upper / Mixed / Lower, from the DUCET
uppercase tertiaries (0008–000C) for root elements, from the tailored string's letters for CLDR-tailored ones —
are compared BEFORE the tertiary weight (upper-first: Upper < Mixed < Lower; lower-first the reverse), so
`A < a` and `AA < Aa < aa` under Danish. **Backwards secondaries** (Canadian French `[backwards 2]`): the level-2
weights are compared from the END of the texts (`cote < côte < coté < côté`); the identical-prefix skip is not
taken for such collators.

**`CaseLevel`** (`[caseLevel on]`, `-u-kc-true`; UTS #35: "a level consisting only of case characteristics will be
inserted in front of tertiary level"): one case weight (lower < mixed < upper; reversed by `caseFirst upper`) per
element that has a weight at the level before it — a primary at primary strength, so "accents ignored, case taken into
account" is `strength primary` + `caseLevel on`, a secondary above it — compared between level 2 and level 3 at EVERY
strength; the tertiary weight then carries no case prefix. **`NumericOrdering`** (`[numericOrdering on]`, `-u-kn-true`):
a maximal run of decimal digits (General_Category Nd, from the table's own Unicode data: the table carries the 77
runs of ten) is one number, ordered by value — a lead element (the digit zero's, one primary lower: before every string
that begins with a digit-like character, as ICU has it, and equal to nothing but another number's lead), the count of
significant digits, then the digits; leading zeros, scripts and widths drop out; the identical-prefix skip is off (a run straddles any
boundary) and `PrefixShapeOf` sees the run as one mapping.

**Keys.** `Collator.GetKey(text)` materializes the same weights into a `CollationKey`; `CompareTo` orders keys as
`Compare` orders texts (a drift test asserts the agreement over a mixed corpus under four collators);

## 5. Tailoring

A locale's order is built in TWO layers over the root table — never a mutation of it (`LocaleCollationResolver.ResolveLocale`):

1. **The CLDR collation of the tag** (`Cldr/README.md`): the locale's rules from the pinned CLDR release, found along
   the CLDR parent chain (its file, its parents', root), for the requested type (`de-u-co-phonebk`) or the file's
   default — turned into weights by `CldrTailoringBuilder` (insertions between root weights, renumbering where a gap
   overflows, script reordering, case bits; canonical closure in `CollationTable.Rebuild`, as for every tailoring)
   together with the settings the rules declare
   (`CollationOptions`). This is the primary source: Spanish ñ, Danish æ ø å + caseFirst, Czech ch, Vietnamese tone
   marks, Russian Cyrillic-first, Chinese pinyin … 135 locale files, cross-checked against the host's ICU.
2. **A `.tailor` file** for the tag or a parent of it in the CLDR chain (`TailoringRules`, format below) — the SITE-OVERRIDE layer:
   numeric weights in the root scale, applied on top through `table.WithTailoring(rules)` (translated through the
   CLDR-tailored table's `WeightMap`s when it renumbered). The shipped `es-ES` / `es` files reproduce the CLDR
   derivation (a drift test keeps them in agreement); `en-US` / `fr-FR` are header-only ("the root order is
   valid"). A site drops an edited copy into `WISEOWL_COBOL_COLLATION_DIR` (or `Collation/` / `Collation/Locales/` beside
   the application) to override a weight without touching CLDR data.

Both go through ONE table construction (`CollationTable.Rebuild(TailoringPlan)`); the result is cached per tag.

**Format** — one mapping per line, `#` comments, blank lines ignored, every number HEXADECIMAL, every weight in
the derived scale the table reports (`Lookup`):

```
@version 17.0.0                 # optional — refused (LocaleCollationException) when it differs from the table's UCA version
@locale es-ES                   # optional — the tailoring's name
# code point   primary secondary tertiary [variable]     — one element (the minimal form)
U+00F1         25718 0020 0002                            # ñ: right after n at level 1
U+00D1         25718 0020 0008                            # Ñ: same primary, uppercase tertiary
# a CONTRACTION: several code points, each with its U+ prefix, then the element(s)
U+006E U+0303  25718 0020 0002
# an EXPANSION: bracket each element
U+00E6         [23EC0 0020 0004] [0000 011F 0004] [24530 0020 0004]
```

To place X immediately after Y at the primary level, give X a primary between `Lookup(Y).Primary` and the next
root primary (any of the free values, which leave out the one just below the digit zero's primary, the lead of a number
under numeric ordering, and no `U+0030` line may move the digit zero onto a primary whose preceding value another
character carries); the shipped `es.tailor` shows the derivation from CLDR's `&N<ñ<<<Ñ`.
An entry REPLACES the whole element sequence of its code point / contraction. **Canonical closure is automatic** —
the same step a CLDR collation goes through (`CollationTable.Rebuild`): a tailored key whose NFD is a different
sequence (a precomposed `ñ`; a contraction keyed `á + U+0323`) also maps that NFD spelling, and every precomposed
character whose decomposition holds a tailored code point is re-derived from its components (tailor `c` and `ç`
moves with it; tailor U+0301 and every letter with an acute does) — so a text collates the same however it is
spelled (`CanonicalClosureDriftTests` checks every decomposable code point, per front-end). Errors name the file and
line (`LocaleCollationException`); a duplicate mapping is an error, not "last wins".

**The failure contract**. Every data problem on the resolution path is ONE type,
`LocaleCollationException` (file, line where it has one, reason): a site CLDR file that cannot be read or parsed (raised
by `CldrLocaleLoader` at the file boundary, cached so it is read once), a `.tailor` that cannot be read or parsed, a
`.tailor` written for another UCA version (`CollationTable.WithTailoring`), and a CLDR collation the builder cannot
number. A problem with ONE CLDR rule (a circular `[import]`, a `[before n]` with nothing before it, a relation with no
reset) is not a failure of the locale: the builder skips the rule and lists it in `Unsupported`. The ONE catch is
`LocaleCollationResolver.ResolveLocale`, which records the failure as `ResolvedLocaleCollation.Failure` over the root order
(the nearest available order); `TryGetOrderingTable` and `IsKnownLocale` answer false (the locale is not available
here), `LocaleManager.GetLocale` throws the failure to its host caller, `CollationRuntime.Warmup` reports it as its
`Warning`, and the compiler's ORDER TABLE check warns COBOL1662 naming the file. Nothing on the path crashes a
compile, a run unit's start-up or a comparison.

**Locale lookup** (`TailoringSearch.ForLocale`, `LocaleCollationResolver.ResolveLocale`): `<tag>.tailor` is
searched — the exact tag (`es_ES` → `es-ES`, case-insensitively), then the language subtag — first in the directory
named by the environment variable **`WISEOWL_COBOL_COLLATION_DIR`**, then in `Collation/` beside the running application,
then among the tailorings embedded in `WiseOwl.Cobol.Runtime.dll` (`Collation/Tailoring/*.tailor`). A locale with no
file collates by the root order, which IS the CLDR order for English, French, German and most European languages
(CLDR's `en.xml`/`fr.xml`: "The root collation order is valid for this language"); `en-US.tailor` and `fr-FR.tailor`
exist so those locales resolve to an explicit, versioned answer and as templates for site-specific overrides.
The "traditional" Spanish variant (ch, ll as letters) is CLDR type `traditional`, not the shipped default.

`ORDER TABLE ordering-name IS literal` names are resolved by `LocaleCollationResolver.TryGetOrderingTable`: an edition's
default table name (`DefaultOrderingTable.All`; case-insensitive, spaces and underscores ignored) → that edition's table; a locale tag with a tailoring → that tailored table; a locale tag .NET recognizes → the
root table; anything else — a locale whose site collation data cannot be used included, its reason being
`ResolveLocale(name).Failure` — → not supported (the COBOL layer raises `EC-ORDER-NOT-SUPPORTED`).

## 6. How the compiler reaches it

The compiler never calls the engine directly. Its collating sequences travel in ONE runtime carrier — the
`CobolCollation` abstract class of `Runtime/Values/Text/` (arms: the native code-unit order, an `ALPHABET`
literal-phrase table, its national twin, and the LOCALE / ordering-table arm over this engine) — and every
comparison consumer (`CobolString.Compare`, `CobolSort`, the indexed-file key comparers, `MAX`/`MIN`, `ORD`/`CHAR`,
`HIGH-VALUE`/`LOW-VALUE`) takes that carrier. Which arm a program gets is decided at bind time from the ALPHABET /
PROGRAM COLLATING SEQUENCE / ORDER TABLE clauses; the locale arm resolves the run-unit's current locale (or the
named one) at each use, as §2023:12.3.7.4 GR7e requires. `docs/rearchitecture/DESIGN-locale-facility.md` §4.4/§4.9 is
the design of that carrier and of its consumers; this README stops at the engine. (Landing state: the carrier (T2)
and the LOCALE arm for the CURRENT-locale `IS LOCALE` phrase with its consumers (T3) implemented; the named `IS LOCALE locale-name` form waits for the LOCALE clause (T1); STANDARD-COMPARE / ORDER TABLE (T7)
per the design's §12 table.) The consumers that compare the SAME values many times — SORT/MERGE
key columns and the indexed-file key comparison — key their values once through the **key cache**
(`Cache/README.md`; `CobolCollation.SupportsKeys` / `KeyOf`); a relation condition streams (`Collator.Compare`),
which is cheaper for one comparison. Nothing is initialized eagerly (`CollationRuntime`): the derived tables decode
on first use, and `WISEOWL_COBOL_COLLATION_WARMUP` or `CollationRuntime.Warmup()` loads them up front for a
latency-sensitive host.

## 7. Verification

- `DefaultOrderingTableTests` — every entry of the three DUCETs, at levels 1 to 4, against weights the test reads from the file.
- `CollationTableTests` — the table loads with the manifest's versions/counts; ASCII + Latin-1 are explicit;
  known weights match the source (scaled); expansions, Hangul, Table 16 implicit weights, non-starters; the
  **drift test** that the committed data, table and manifest agree (SHA-256).
- `CollationEngineTests` — the root order (case tertiary, accents secondary, digits before letters, forward
  secondaries), strengths, ß/æ expansions, canonical equivalence incl. reordering, the Thai contraction, Hangul and
  Han, shifted vs non-ignorable, keys ⇄ compare agreement over a corpus, ill-formed input, and the **ICU
  cross-check** of the root order on a Latin-1/Greek/Cyrillic corpus.
- `CollationTailoringTests` — the format, the shipped files, resolution and fallback, Spanish ñ (incl. canonical
  closure), version guard, disk loading, ordering-table names.
- `CollationConformanceTests` — the CLDR conformance test files (`CollationTest_CLDR_NON_IGNORABLE_SHORT.txt`,
  `CollationTest_CLDR_SHIFTED_SHORT.txt`, release-48-2): every consecutive pair non-decreasing at Identical
  strength. The committed 1-in-25 samples run always; the full files run when `WISEOWL_COBOL_UCA_CONFORMANCE_DIR`
  names their directory. **Full run: 206,298 + 227,809 lines, 0 violations.**
- `CldrLocaleLoaderTests` — every pack file parses (0 unsupported constructs), the rule syntax, the JSON mirror,
  the `-u-` keys and the parent chain, and the locale orders (Spanish, German phonebook, Danish, Swedish, Canadian
  French, Russian / Croatian / Arabic / Hebrew reordering, Czech, Hungarian, Vietnamese, Thai, POSIX, Chinese,
  Japanese, Korean), keys ⇄ compare agreement per locale, the `.tailor` ⇄ CLDR agreement for Spanish, ordering-table
  names. `CldrIcuCrossCheckTests` — 29 locales pair-by-pair against the host's ICU (a documented release
  difference allowed).
- `CollationKeyCacheTests` — the cache (§ `Cache/README.md`); `LocaleManagerTests` — selection, CLDR reporting,
  `CollationRuntime` initialization and warm-up; `GraphemeBreakerTests` — segmentation, the full
  `GraphemeBreakTest.txt`, and the interplay with normalization and collation.

## 8. Regenerating

```
python scripts/collation/generate-collation-table.py        # reads data/unicode/, writes the four Data/*.bin + manifests
dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter FullyQualifiedName~Collation
```

```
python scripts/collation/pack-cldr-collation.py             # reads data/unicode/cldr/, writes Cldr/Data/cldr-collation.zip + manifest
python scripts/unicode/generate-grapheme-table.py           # reads data/unicode/, writes ../Unicode/Segmentation/Data/grapheme-break.bin + manifest
```

Bump the pinned inputs by replacing the files under `data/unicode/` (record the new URLs/versions in
`data/unicode/SOURCES.md`), regenerate the artifacts of the three generators, re-run the tests — including the full conformance files
of the SAME CLDR tag and the ICU cross-check — and commit data, tables, pack, manifests and any tailoring whose
`@version` changes, together. The files under `data/unicode/ducet/` are never bumped: each is the version its COBOL edition's table has. A `.tailor` file's numeric weights are relative to the table version its `@version`
names; the version guard refuses a stale one. The table format is 4 (reordering groups with the
reach of the DUCET's variables, case bits and the decimal-digit runs `numericOrdering` reads); the runtime reads format 4 only.

## 9. The pipeline at a glance

```
text ──► (combining mark? → NFD, the table's own) ──► collation elements (contractions, expansions, Hangul, implicit)
     ──► level 1 … level 4 weights per CollationOptions (strength · alternate/maxVariable · caseFirst · backwards)
     ──► Compare (streamed) │ GetKey (materialized) ──► CollationKeyCache (SORT/MERGE, INDEXED keys, GetKey API)

locale tag ──► CldrLocaleLoader.ResolveCollation (file chain, -u-co- type, -u- keys)
           ──► CldrTailoringBuilder (rules → table + options)  ──► .tailor layer (site override)
           ──► ResolvedLocaleCollation (cached per tag) ──► LocaleManager / LocaleCollation / ORDER TABLE
```

`../../README.md` (the runtime's text-processing overview) puts the collation, normalization, segmentation, locale,
CLDR and cache pipelines side by side.
