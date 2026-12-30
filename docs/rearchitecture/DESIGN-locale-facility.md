> # The locale facility is IMPLEMENTED (owner decision)
> Registered in `docs/DESIGN.md` §0.5 and `docs/DOC_INDEX.md`.
>
> **The four owner decisions, verbatim of record:**
> - **Q1 — IMPLEMENT the A.4.9 locale module.** Wise Owl COBOL claims support for Annex A.4.9 items 1–13:
>   CONFORMANCE.md §5's A.4.9 row reads Claimed.
> - **Q2 — the two defaults come from ENVIRONMENT VARIABLES** (DETERMINATION L2): `WISEOWL_COBOL_USER_LOCALE`
>   (else the process `CultureInfo.CurrentCulture`, else `INVARIANT`) and `WISEOWL_COBOL_SYSTEM_LOCALE` (else
>   `CultureInfo.InstalledUICulture`, else `INVARIANT`), read ONCE at run-unit activation (L3).
> - **Q3 — YES, a locale-based collating sequence IS offered for INDEXED file keys** (DETERMINATION L8;
>   the key locale is captured at OPEN and the cross-locale key-order caveat is documented).
> - **Q4 — `STANDARD-COMPARE` / the `ORDER TABLE` clause are implemented over Unicode CLDR + UCA data** (tables derived
>   from it, never a hand-vendored ISO 14651 file). The
>   conformance statement Wise Owl COBOL makes, VERBATIM and nowhere reworded:
>   **"Implements collation behavior consistent with ISO/IEC 14651 through derived tables and CLDR/UCA data."**
>   (CONFORMANCE.md §2 A.3 item 25, §4 LOCALE and §5 A.4.9 carry that sentence.)
>
> **The owner's COLLATION guidance:** the collation realization is Wise Owl COBOL's OWN
> DERIVED CLDR/UCA engine (`src/WiseOwl.Cobol.Runtime/Collation/`, README there) — a table generated from the pinned
> CLDR release-48-2 root collation + UCD 17.0.0 data, embedded in the runtime, with its own NFD — and NOT .NET's
> ICU `CompareInfo`. Measured reason: the host's bundled ICU
> lags Unicode, so an INDEXED file's key order or a SORT's output would
> depend on the host; a versioned table gives one order everywhere. §4.4/§4.9 below are based on it; the ICU
> `CompareInfo` remains a cross-check oracle in the tests only.
> **The diagnostics of §7** begin at COBOL1662.


Status: **IMPLEMENTED (§12).** Owns its 42 traceability-inventory rows.
Repo path: `docs/rearchitecture/DESIGN-locale-facility.md`; registered in `docs/DESIGN.md` §0.5 and
`docs/DOC_INDEX.md`.

Scope: the **whole** locale facility the standard defines — Annex A.4.9 items 1–13 plus the rules the module
reaches into: the SPECIAL-NAMES `LOCALE` clause and the `ALPHABET … IS LOCALE` phrase (§2023:12.3.7), the
OBJECT-COMPUTER `CHARACTER CLASSIFICATION` clause (§2023:12.3.6), the `SET` set-locale/save-locale formats
(§2023:14.9.39 formats 11/12), locale-based comparison (§2023:8.8.4.2.7 / §2023:8.8.4.2.9 / §2023:8.8.4.2.11), the locale-edited
`PICTURE` format 2 (§2023:13.18.40), the four locale intrinsic functions (§2023:15.51–§2023:15.54), the `LOCALE` phrase of
`LOWER-CASE`/`UPPER-CASE`/`NUMVAL-C`/`TEST-NUMVAL-C` (§2023:15.57 / §2023:15.97 / §2023:15.68 / §2023:15.94), `STANDARD-COMPARE`
plus the `ORDER TABLE` clause (§2023:15.85, A.4.9 item 11 + A.3 item 25), the six `EC-LOCALE-*` conditions and
`EC-ORDER-NOT-SUPPORTED` (§2023:14.6.13.1.6), and the locale-identification state machine (§2023:14.6.6).

Companion docs — this one defers to them, never duplicates them:
`DESIGN-frontend-grammar.md` (superset parse / construct-id annotation), `DESIGN-version-conformance-pipeline.md`
(the one edition gate), `DESIGN-edition-framework.md` (`constructs/`, reserved/context-sensitive words),
`DESIGN-runtime-library.md` (`RunUnit` state ownership), `DATA_MODEL_DESIGN.md` (PICTURE/category),
`CONDITIONS_EXCEPTIONS_DESIGN.md` (EC raise/declarative machinery), `INTRINSICS_DESIGN.md`
(the intrinsic catalog + renderer).

> **Every semantic claim below carries a clause validated with `python scripts/spec/cite.py --check`.** The PICTURE
> locale rules are in **§2023:13.18.40.5 (Editing rules)**, a subclause separate from *General rules*, and the
> figurative-constant locale rules in **§2023:8.3.3.6.4**.
> ⚠ The printed **index** disagrees with the body on several locale entries (it points EC-LOCALE-SIZE at
> "13.18.36", which is the LOWLIGHT clause, and EC-LOCALE-INVALID-PTR at "14.9.35.4", which is REWRITE), so every
> clause number here is the body's own heading.

---

## 0. Hard invariants this design upholds

1. **Typed-native only.** A locale never introduces a byte substrate. Every locale-touching value is a .NET
   `string` (UTF-16, the D-N1 native repertoire) or a scaled integer. The saved-locale "pointer" of §2023:14.9.39
   format 12 is a **managed handle**, never an address into a byte image (§4.3 below).
2. **Spec-first.** Every rule cites ISO/IEC 1989:2023 and every citation is `--check`ed. Where the standard
   leaves a choice to the implementor, this document makes the choice **explicitly, in one place**, marks it
   `⚖ DETERMINATION`, and names the §2023:4.2.7 documentation duty it discharges.
3. **One mechanism per job.** There is exactly ONE current-locale state (on `RunUnit`), ONE collation
   abstraction (§4.4), ONE LC_MONETARY field model shared by PICTURE editing *and* NUMVAL-C parsing (§4.6),
   ONE locale-resolution path shared by every reference form.
4. **Four editions in one compiler.** The whole facility is COBOL-2002+ (§6). Every construct has a
   `constructs/` row; nothing parses differently per `--std` except where a word is free at COBOL-85 (§6).
5. **One carrier, not an overload per arm.** Locale comparison is an *algorithm*, not a weight table. An overload
   of `CobolString.Compare` for each kind of sequence would be a set that every call site must choose between, so
   every sequence that is not the native one is a `CobolCollation` (§4.4).

---

## 1. Current state

Every surface of A.4.9 items 1–13 is implemented (§12) and claimed: `docs/CONFORMANCE.md` §5's A.4.9 row reads
Claimed, and §4.1–§4.10 describe each surface. The compiler registers the names of all six locale conditions —
`ExceptionCatalog.cs` holds `EC-LOCALE-IMP` (Imp) and `EC-LOCALE-INCOMPATIBLE`, `EC-LOCALE-INVALID`,
`EC-LOCALE-INVALID-PTR`, `EC-LOCALE-MISSING`, `EC-LOCALE-SIZE` (all Fatal), which match §2023:14.6.13.1.6's table
exactly (five rows `--check`ed) — and each of the five fatal ones has a raise site (§4.10), because the relief of §2023:14.6.13.1.1
covers only level-3 exception-names of optional language elements that the implementor has not implemented.

A.4.1 — "*An implementation shall accept the syntax and provide the functionality for an optional element only when
support for that language element is claimed by the implementor*" (`--check` OK) — and §2023:4.2.7, which requires the
implementor to "*identify in user documentation the optional language elements for which that implementor claims
support*" (`--check` OK), are met by that claim and by `docs/CONFORMANCE.md` §4 LOCALE.

---

## 2. The complete feature, enumerated from the standard

A.4.9 is thirteen items (all `--check`ed). Every one is implemented.

| A.4.9 | Element | Clause | Design § |
|---|---|---|---|
| 1 | `EC-LOCALE` / `EC-ORDER-NOT-SUPPORTED` in RAISING / USE / PERFORM WHEN / RAISE / `>>TURN` | §2023:14.6.13 | §4.10 |
| 2 | `LOCALE-COMPARE` | §2023:15.51 | §4.8 |
| 3 | `LOCALE-DATE` | §2023:15.52 | §4.7 |
| 4 | `LOCALE-TIME` | §2023:15.53 | §4.7 |
| 5 | `LOCALE-TIME-FROM-SECONDS` | §2023:15.54 | §4.7 |
| 6 | `LOWER-CASE` LOCALE keyword | §2023:15.57 | §4.5 |
| 7 | OBJECT-COMPUTER `CHARACTER CLASSIFICATION` | §2023:12.3.6 | §4.5 |
| 8 | `PICTURE` format 2 (locale) | §2023:13.18.40 | §4.6 |
| 9 | `SET` formats 11 (set-locale) / 12 (save-locale) | §2023:14.9.39 | §4.3 |
| 10 | SPECIAL-NAMES `LOCALE` clause + `LOCALE` phrases of `ALPHABET` | §2023:12.3.7 | §4.1 / §4.4 |
| 11 | `STANDARD-COMPARE` | §2023:15.85 | §4.9 (also A.3 item 25) |
| 12 | `TEST-NUMVAL-C` LOCALE keyword + locale-name-1 | §2023:15.94 | §4.6 |
| 13 | `UPPER-CASE` LOCALE keyword | §2023:15.97 | §4.5 |

Two rules outside A.4.9 that the module *reaches into* and that no A.4.9 item names — they are part of the
feature and are designed here:

- **Figurative HIGH-VALUE / LOW-VALUE under a locale-based program collating sequence.** §2023:8.3.3.6.4 GR6:
  "*When locale category LC_COLLATE is in effect for the program collating sequence, HIGH-VALUES is the
  character, or multiple-character combination, that has the highest ordinal position in the collating
  sequence specified by the locale in effect*" (`--check` OK; GR7 is the LOW-VALUES twin). §4.4.4.
- **`CHAR` / `ORD` over a locale-based program collating sequence.** §2023:15.15.4 RV1 and §2023:15.70.4 RV1 define both
  over "*the alphanumeric program collating sequence*" (both `--check` OK), and §2023:15.15.3 AR2 bounds the CHAR
  argument by "*the number of positions in the alphanumeric program collating sequence*" (`--check` OK).
  §4.4.5.

---

## 3. Architecture — the five seams

```
SOURCE                                   COMPILER                                 RUNTIME (RunUnit)
──────                                   ────────                                 ─────────────────
SPECIAL-NAMES. LOCALE fr IS "fr_FR" ─┐
ALPHABET a IS LOCALE [fr]            ├─► Binding model                            LocaleState
OBJECT-COMPUTER. CHARACTER           │     · LocaleSymbol   (name → identification) · one slot per LC_* category
   CLASSIFICATION IS fr              │     · LocaleRef      (named | current)       · UserDefault / SystemDefault
PIC +$9.9 LOCALE fr SIZE IS 10      ─┘     · AlphabetDef    (native|table|locale)   · saved locales (handles)
                                                     │                                        │
SET LOCALE LC_COLLATE TO fr ─────────► BoundSetLocale ┼──────── emits ─────────────► LocaleState.SetFrom*(cats, …)
SET p TO LOCALE LC_ALL ──────────────► BoundSaveLocale┘                              LocaleState.Save() → handle
                                                     │
IF a > b  (PCS is locale-based) ─────► relation condition, its AlphabetDef ─────────► CobolCollation.Compare
FUNCTION LOCALE-DATE(d fr) ──────────► BoundIntrinsicCall(+LocaleRef) ────────────► CobolLocale.Date(d, tag)
PIC … LOCALE … SIZE                 ─► PicInfo.LocaleEdit ────────────────────────► CobolLocaleEdit.Format
FUNCTION LOWER-CASE(x LOCALE fr) ────► BoundIntrinsicCall(+LocaleRef) ────────────► CobolLocale.LowerCase(x, tag)
```

The **five seams**, each singular:

- **S1 · `LocaleSymbol` (compile time).** One symbol table entry per SPECIAL-NAMES `LOCALE` clause, holding the
  *external identification* only. Nothing about the locale is resolved at compile time — §2023:8.1.5: "*When a
  locale is specified, the associated ordering is determined at runtime*" (`--check` OK).
- **S2 · `LocaleRef` (bound tree).** The single "which locale" operand used by every consumer: `Named(symbol)`
  or `Current`. Every rule in §2023:14.6.6 that says "*if a locale-name is specified … otherwise the current
  locale*" is this one type; there is no second spelling.
- **S3 · `LocaleState` (run unit).** The current locale, per category, plus the two defaults and the saved-locale
  table. Owned by `RunUnit` alongside `Exceptions`, `External`, `Switches`, `Files`, `Clock`.
- **S4 · `CobolCollation` (runtime).** ONE comparison abstraction; its implementations are the two literal-phrase
  tables and the locale's order, and the native sequence needs none.
- **S5 · `LocaleFacts` (runtime).** The resolved snapshot of one locale's culture data (LC_CTYPE / LC_MONETARY /
  LC_TIME) over .NET `CultureInfo`, cached per locale tag; LC_COLLATE is the derived engine's (§4.4). The single
  place where the .NET mapping and its documented limits live (§8).

---

## 4. The design in detail

### 4.1 The SPECIAL-NAMES `LOCALE` clause and the locale-name (A.4.9 item 10)

**Format** (§2023:12.3.7.2, `--check` OK on `LOCALE locale-name-1 IS`):
`LOCALE locale-name-1 IS { external-locale-name-1 | literal-4 }`, repeatable.

- `locale-name-1` is a **user-defined word** — §2023:8.3.2.2 lists `— locale-name` among the user-defined word types
  (`--check` OK) — and §2023:8.3.2.3.7 makes `external-locale-name` a **system-name**: "*An external-locale-name
  identifies a locale that specifies a set of cultural elements. This locale is provided in the operating
  environment*" (`--check` OK).
- `literal-4` "*shall be alphanumeric or national*" (§2023:12.3.7.3 SR10, `--check` OK) and shall be neither a
  symbolic-character figurative constant nor a zero-length literal (SR11).
- Scope: §2023:12.3.7.4 GR1 — "*All clauses specified in the SPECIAL-NAMES paragraph of a source unit that contains
  other source units apply to each directly or indirectly contained source unit*" and locale-names "*may be
  referenced from any directly or indirectly contained source unit*" (`--check` OK). The SPECIAL-NAMES
  symbol inheritance carries this; a locale-name is one of its name kinds.
- §2023:12.3.7.3 SR3: in an **interface definition** the ALPHABET, CURRENCY, DECIMAL-POINT and LOCALE clauses are
  the only permitted clauses (`--check` OK) — so the interface-definition SPECIAL-NAMES filter admits
  the LOCALE clause.

**⚖ DETERMINATION L1 — what an external identification means.** §2023:12.3.7.4 GR5: "*When the LOCALE clause is
specified, locale-name-1 references a locale identified by external-locale-name-1 or the value of literal-4.
The implementor specifies the allowable external-locale-names and the allowable content of literal-4*"
(`--check` OK). §1 (Scope) confirms this document "*does not specify … The mechanism by which locales are
defined and made available on a processor*" (`--check` OK). Wise Owl COBOL's specification:

1. The external identification is a **language tag** (BCP 47: `fr-FR`, `de-CH`, `ja-JP`, `zh-Hant`), a name of
   Windows' own (`German_Germany.1252`, `zh-CHS`; `OperatingSystemLocaleNames`), or the root locale, spelled
   `INVARIANT`, `ROOT`, `C` or `POSIX`.
2. A **POSIX spelling is normalized** before lookup: `ll_CC[.codeset][@modifier]` → `ll-CC`; the `.codeset`
   suffix is *ignored* (the runtime repertoire is UTF-16 by the D-N1 invariant, so a codeset suffix cannot
   change it). A `@modifier` that is a CLDR collation type becomes the BCP 47 extension `-u-co-<type>`, one of the
   GNU C library's names the script or the currency (`sr_RS@latin` is `sr-Latn-RS`), and any other makes the
   locale *unavailable*. `fr_FR`, `fr_FR.UTF-8` and `fr-FR` therefore
   all identify the same locale — which matters because `fr_FR` is a legal COBOL word (§2023:8.3.2.1 admits the
   underscore) and so appears in the `external-locale-name-1` branch, while `"fr_FR.UTF-8"` appears in the
   `literal-4` branch.
3. Both branches SELECT a locale by the same normalized key. §2023:8.5.3.1 GR2's "*same external identification*"
   equivalence test (`--check` OK) does not use that key: the identification is the external-locale-name or the literal
   value itself, compared as written (`LocaleIdentification.SameExternalIdentification`): two literals character for
   character, a word against a word or a literal without regard to case. The relation is not transitive, so an identity
   text (`TypeIdentityText`) carries its locales beside the rest of the text and compares them by the relation.
4. **Availability is a run-time property, not a compile-time one.** The compiler never resolves a tag — a locale
   absent at compile time may be present at run time and vice versa. A locale is available when it is the root, has
   CLDR collation data or a site `.tailor`, or is a culture .NET recognizes
   (`LocaleCollationResolver.IsKnownLocale`, the one rule). An unavailable locale raises `EC-LOCALE-MISSING` at the
   point of use (§4.10).
5. **One canonical spelling, one resolution**. The normalized key is a canonical BCP 47 tag,
   `Runtime/Globalization/LocaleTag`: `_` read as `-`, `root` / `und` as the root `""`, the language lower-case, a
   script title-case, a region upper-case, the `-u-` extension lower-case. `LocaleIdentification.Normalize` owns the
   POSIX half (`C` / `POSIX` / `INVARIANT`, `.codeset`, `@modifier`) and hands the rest to `LocaleTag`; the CLDR
   loader's tag (`CldrLocaleTag`, which reads the extension's collation keys), the `.tailor` lookup, the CLDR file
   names, `LocaleFacts`' culture lookup and the engine's cache all read `LocaleTag`, so no second spelling rule exists. The `.tailor` lookup walks the same CLDR inheritance chain as the data (`CldrLocaleLoader.Chain`, via `TailoringSearch.Candidates`: `nb` → `no`, `es-MX` → `es-419` → `es`, script truncation), so a site `no.tailor` applies to `nb` and no second chain exists.
   The engine resolves each canonical tag once (`LocaleCollationResolver.ResolveLocale` → `ResolvedLocaleCollation`, which also
   carries the availability verdict and the collator), and the host's `LocaleManager` normalizes a name by this same
   L1 rule and returns that resolution: a host and a program select the same locale by the same spellings.

*Rejected alternative:* validating the culture name at bind and erroring. It would make compilation depend on
the build machine's installed ICU data, and §2023:8.1.5 puts the resolution at run time.

**Grammar.** `localeClause` (`Core/CobolEnvironment.g4#localeClause`) recognizes the clause by its shape
(`LocalePredicates.localeClauseAhead`), because LOCALE is an ordinary word at COBOL-85 (§6). The binder
(`SpecialNamesBinder.LocaleBind`) declares a `LocaleSymbol`, checks SR10 (the literal's class) and SR11 (no figurative
constant, no zero-length literal), and refuses a locale-name declared twice.

### 4.2 `LocaleRef` — the one "which locale" operand

```csharp
// Model/Binding/Model/LocaleSymbol.cs
public readonly record struct LocaleRef(LocaleSymbol? Named)
{
    public static readonly LocaleRef Current = new((LocaleSymbol?)null);
    public bool IsCurrent => Named is null;
}
```

Every consumer takes a `LocaleRef` and the *category* it needs. §2023:14.6.6 states the selection rule six times,
once per consumer, and every one is "named else current" (all `--check` OK):

| Consumer | Category | §2023:14.6.6 rule |
|---|---|---|
| `PICTURE` format 2 editing / de-editing | LC_MONETARY | r6 |
| `LOCALE-COMPARE` | LC_COLLATE | r7 |
| `LOCALE-DATE` / `LOCALE-TIME` | LC_TIME | r8 |
| `ALPHABET … IS LOCALE` as PCS | LC_COLLATE | r4 (+ §2023:12.3.6.4 GR12) |
| SORT/MERGE `COLLATING SEQUENCE` naming a locale alphabet | LC_COLLATE | r5 |
| `CHARACTER CLASSIFICATION` | LC_CTYPE | r2 |

`LOCALE-TIME-FROM-SECONDS` is not named in r8; its own §2023:15.54.4 RV1/r2 supply the same rule and the `t_fmt`
field (`--check` OK), so it routes identically. `NUMVAL-C`/`TEST-NUMVAL-C` take LC_MONETARY from their own
§2023:15.68.3 AR5a (`--check` OK); `LOWER-CASE`/`UPPER-CASE` take LC_CTYPE from §2023:15.57.4 RV2 / §2023:15.97.4 RV2
(`--check` OK).

### 4.3 `LocaleState` — the run-unit carrier, and `SET` formats 11/12 (A.4.9 item 9)

**The state model** is fixed by §2023:8.2.1 and §2023:14.6.6:

- "*At the time a run unit is activated, the current runtime locale is set to the user default locale and
  remains in effect for the run unit until another runtime locale is established*" (§2023:8.2.1, `--check` OK);
  §2023:14.6.6 GR1 repeats it per category.
- A `SET` switches only the named categories: "*the new locale becomes the current locale for the run unit for
  the switched categories; the current locale remains unchanged for categories that are not switched*"
  (§2023:14.6.6 GR3, `--check` OK), and "*Each locale category specified remains in effect for the duration of the
  run unit or until another SET statement specifying that category is processed*" (§2023:14.9.39.4 GR25,
  `--check` OK).
- ⚠ **A callee's switch is NOT unwound.** §2023:14.6.6 GR9: "*Upon return of control from another COBOL runtime
  element, the locale in effect for each locale category at the time of exit from the returning runtime
  element becomes the current locale for that category*" (`--check` OK). So there is no save/restore on CALL —
  the state is genuinely run-unit-scoped, and the responsibility to restore is the callee's (§2023:14.6.6 NOTE).
  This is why `LocaleState` hangs off `RunUnit` and **not** off the module/activation stack.
- "*While there is always a current locale for the entire run unit, it has effect only for compilation units
  using language features that reference a locale*" (§2023:8.2.1, `--check` OK) — so a program with no locale
  feature pays only the reading of the two defaults, when the run unit is created.

```csharp
// Runtime/Control/LocaleState.cs   (a RunUnit-owned property, beside Exceptions/External/Switches/Files/Clock)
public sealed record LocaleValue(string Collate, string Ctype, string Messages, string Monetary, string Numeric, string Time);
[Flags] public enum LocaleCategorySet { None, Collate = 1, Ctype = 2, Messages = 4, Monetary = 8, Numeric = 16, Time = 32, All = 63 }
public sealed class LocaleState
{
    public LocaleValue UserDefault { get; private set; }   // §2023:8.2.1 — set only by SET LOCALE USER-DEFAULT TO … (GR22)
    public LocaleValue SystemDefault { get; }              // §2023:8.2.1 — read-only from COBOL
    public LocaleValue CurrentLocale { get; }              // per category; a COPY of the user default at activation (r1)
    public void SetFromLocale(LocaleCategorySet cats, string external);   // GR23a / GR24 EC-LOCALE-MISSING
    public void SetFromSaved(LocaleCategorySet cats, ManagedPointer? p);  // GR23a / GR21 EC-LOCALE-INVALID-PTR
    public void SetFromUserDefault(LocaleCategorySet cats);  public void SetFromSystemDefault(LocaleCategorySet cats);
    public void SetUserDefaultFromLocale(string external);   public void SetUserDefaultFromSaved(ManagedPointer? p);
    public SavedLocalePointer Save(bool userDefault);      // GR26 / GR27 — a typed ManagedPointer, owned by THIS state
}
```
A locale is a value PER CATEGORY (`LocaleValue`): a tag-identified locale has the same tag in every slot; a SAVED
locale is the snapshot of a state whose categories may differ, and restoring LC_TIME from it takes its LC_TIME slot.
The saved-locale handle is a typed `ManagedPointer` subclass carrying its owner and snapshot, so its validity is its
type and its owner; handles are numbered monotonically and never reused (L4).

**⚖ DETERMINATION L2 — the two defaults.** §2023:8.2.1 requires: "*The implementor shall specify the manner in which
the user default locale is defined and shall provide at least one user default locale…*" and the same sentence
for the system default (both `--check` OK), and "*The capability of setting the system default locale from
COBOL is not provided*" (`--check` OK). Wise Owl COBOL:

| Concept | Source, in precedence order | Rationale |
|---|---|---|
| user default | `WISEOWL_COBOL_USER_LOCALE` env var → `CultureInfo.CurrentCulture.Name` at run-unit activation → `INVARIANT` | .NET already derives `CurrentCulture` from the user's regional settings (Windows) or `LC_ALL`/`LC_CTYPE`/`LANG` (POSIX), which is exactly ISO 9945's user default. The env override exists so a **golden test is reproducible on any host** (§10). |
| system default | `WISEOWL_COBOL_SYSTEM_LOCALE` env var → `CultureInfo.InstalledUICulture.Name` → `INVARIANT` | The OS-installed culture is the machine-wide value; COBOL cannot set it, matching the §2023:8.2.1 prohibition. |

A variable that names a locale that is not available stops the run at its first activation (`LocaleState.RefuseAnUnavailableDefault`), as every setting the runtime cannot use does.

§2023:8.2.1 also fixes the non-COBOL interaction: a default switched by a non-COBOL module "*is not utilized by
COBOL unless a SET statement is executed to make it the current runtime locale*", and it is implementor-defined
"*whether, and for which locale categories, a switch of current locale by a non-COBOL runtime module is
utilized by COBOL*" (both `--check` OK). **⚖ DETERMINATION L3:** Wise Owl COBOL *never* observes a foreign switch —
`LocaleState` is authoritative and is read from `CultureInfo` **once**, at run-unit activation. A subsequent
`Thread.CurrentThread.CurrentCulture = …` by a hosting .NET application has no effect on COBOL semantics, and
`SET LOCALE … TO USER-DEFAULT` / `SYSTEM-DEFAULT` after it still gives the run unit's own default. The "unless a SET
statement is executed" of §2023:8.2.1 is a necessary condition, not a promise that the SET sees the switch: whether a
locale set by a non-COBOL module "*is recognized in COBOL*" is the implementor's to specify (§2023:14.6.6 GR1; Annex
A.1 item 120), for the user-default locale by name in §2023:D.14.3.2.3 (all `--check` OK). This
is the only choice compatible with `RunUnit`'s `AsyncLocal` ambient model and with reproducible goldens.

**SET format 11 (set-locale)** — §2023:14.9.39.2 general format (`--check` OK on the format 12 line;
format 11's figure sits immediately above it). Three syntax rules bind (`--check` OK): SR25 "*If
USER-DEFAULT is specified as the first operand, identifier-10 or locale-name-1 shall be specified in the TO
phrase*"; SR26 "*Locale-name-1 shall be specified in the LOCALE clause of the SPECIAL-NAMES paragraph*"; SR27
"*Identifier-10 shall reference an elementary data item of category data-pointer*".

⚠ **The category brace carries CHOICE INDICATORS.** The transcription's figure note records the pair of `|`
bars inside the inner LC_ brace, and §2023:5.2.6.4 (`--check` OK on "*in any order*") makes that "one or more of
the alternatives … but any single alternative shall be specified only once … The alternatives may be specified
in any order". So `SET LOCALE LC_NUMERIC LC_TIME TO fr` is legal and the grammar accepts a **set** of
categories, in any order, each at most once; a scalar category would reject legal source. `BoundSetLocale` therefore
carries a `LocaleCategorySet` (a `[Flags]` enum), never a single category.

General rules (all `--check` OK): GR22 — `LOCALE USER-DEFAULT TO x` sets the *user default* to x; GR23a/b/c —
a category list sets the current locale for those categories from locale-name-1, identifier-10 (a saved
locale), USER-DEFAULT, or SYSTEM-DEFAULT; GR24 — an unavailable locale-name-1 sets `EC-LOCALE-MISSING`; GR25 —
run-unit duration. `LC_ALL` names every category, including "*any other categories included in the locale*"
(§2023:8.2.1 table, `--check` OK on the `LC_COLLATE | Collating sequence` row) — for Wise Owl COBOL the set is exactly
the six named categories, since a `CultureInfo` exposes no others.

**SET format 12 (save-locale).** §2023:14.9.39.4 GR26 (`--check` OK): "*If LC_ALL is specified, the current locale
is saved and a reference to the saved locale is placed into the pointer data item referenced by
identifier-11*"; GR27 is the USER-DEFAULT twin. §2023:14.9.39.3 SR28: identifier-11 is category **data-pointer**.
§2023:14.9.39.4 GR21 (`--check` OK): a pointer that does not "*reference saved locale information*" sets
`EC-LOCALE-INVALID-PTR` and the SET is unsuccessful; GR21's second paragraph defines "saved locale" as *a
locale and its category information as established with a set-locale format of the SET statement*.

**⚖ DETERMINATION L4 — the saved-locale pointer is a managed handle.** Invariant 1 forbids an address into a
byte image. A `SET p TO LOCALE LC_ALL` keeps a `SavedLocalePointer` (an immutable six-slot snapshot) in the run
unit's `_saved` table, one for each distinct content, and stores that handle in the data-pointer. A reference stays
good for the run unit, because a pointer or a file record can hold it, so the table is what bounds a program that saves
its locale in a loop. Two references to equal content are one reference and compare equal: a snapshot never changes, so
no SET can tell them apart.
`SET LOCALE cats TO p` looks the handle up; **any** pointer value that is not a live handle — NULL, a
`SET p TO ADDRESS OF x` pointer, a handle from a different run unit — sets `EC-LOCALE-INVALID-PTR` and leaves
the state unchanged. The handle space is per-run-unit and is not reused, so a stale handle is detectable
rather than aliasing.

**Grammar.** One rule, `setLocaleStatement` (`Core/CobolProcedure.g4`), whose two alternatives are the two formats:

```antlr
setLocaleStatement
    : {Locale.setLocaleAhead()}? SET formatWord formatWord+ TO setLocaleSource          // format 11
    | {Locale.saveLocaleAhead()}? SET setReceivingIdentifier TO formatWord formatWord+   // format 12
    ;
```

Both predicates are at the left edge, so a false one makes the alternative non-viable and the ordinary SET forms are
chosen. `setLocaleSource` is `USER-DEFAULT`, `SYSTEM-DEFAULT` or one identifier: `locale-name-1` and `identifier-10`
are one `sendingIdentifier` in the grammar, and `SetLocaleBinder` splits them (a locale-name resolves in the locale
symbol table; anything else must be a data-pointer per SR27). Two grammar alternatives would need unbounded
lookahead. The repetition of the category is licensed by the figure's choice indicators (§2023:5.2.6.4); the binder
enforces "each at most once" and reports a duplicate, because the *grammar* cannot.

⚠ **The seven LC_ words are CONTEXT-SENSITIVE, not reserved** — §2023:8.9's context-sensitive word table lists
`LC_ALL … LC_TIME` each against the construct "SET statement", so `LC_TIME` must remain usable as a
user-defined word elsewhere. They therefore arrive as ordinary words and are recognized **by text**
inside `setLocaleStatement`, exactly as the grammar does for `UCS-4`/`UTF-8`/`UTF-16` in the ALPHABET
clause. They are rows of `context-sensitive-words.json`, not of `reserved-words.json`;
`>>COBOL-WORDS` handling comes from the context-sensitive machinery. `LOCALE`,
`USER-DEFAULT` and `SYSTEM-DEFAULT` *are* reserved from 2002, in `reserved-words.json`.

### 4.4 Collation — the one abstraction (A.4.9 item 10; §2023:8.8.4.2.7/.9/.11)

#### 4.4.1 The one carrier

§2023:8.8.4.2.7 (`--check` OK): "*Two kinds of comparison are defined: standard comparison and locale-based
comparison. Locale-based comparison is used when the alphanumeric program collating sequence in effect is
locale based; otherwise, standard comparison is used*"; §2023:8.8.4.2.9 is the national twin (`--check` OK).
§2023:8.8.4.2.11 then defines the locale kind (all three sentences `--check` OK):

1. "*When local-based comparisons are specified for purposes of comparison, trailing spaces are truncated from
   the operands except that an operand consisting of all spaces is truncated to a single space.*" — **no space
   padding**, unlike every other COBOL comparison.
2. "*Comparison then proceeds by the algorithm associated with the collating sequence defined by category
   LC_COLLATE from the current locale. This may be a culturally-sensitive comparison, and is not necessarily
   performed character-by-character.*"
3. "*If the locale does not define a collating sequence for all characters of the operands, the
   EC-LOCALE-INCOMPATIBLE exception condition is set to exist.*"

A carrier of per-character weights cannot serve this kind: sentence 1 pads nothing, where a comparison by weights
pads the shorter operand and weighs the pad, and sentence 2 leaves no per-character weights to hand out.

`CobolCollation` (`Runtime/Values/Text/CobolCollation.cs`) is the
single carrier; the arms are its implementations. The NATIVE sequence has NO carrier object — it is the
two-argument `CobolString.Compare(l, r, pad)` and a `null` in every optional collation slot, so an ordinary program's
generated text names no collation; `AlphanumericCollation` and `NationalCollation` are the two table arms, one
implementation (`LiteralPhraseCollation`) with binder-computed HIGH-/LOW-VALUE; `LocaleCollation` is the locale arm.
`CobolString.Compare` and `ThruMember`, and their figurative-constant twins `CompareFig` and `ThruMemberFig`, each have
exactly the two forms {`char pad`, `CobolCollation`}, and the membership test under a carrier has ONE implementation, on
the base class; `CobolSort`, the indexed-file
registration (`CobolFile`/`FileRegistry`/`IndexedConnector`), `MaxString`/`MinString`/`OrdMax`/`OrdMin`, `Char`/
`CharNational`/`Ord` all take the carrier. The emitters render every carrier through ONE method,
`Lowering/Roslyn/CollationEmit.cs` (`__COLLATE`/`__COLLATE_NAT` for the PCS, an inline instance for a statement or
file alphabet that is not the PCS) — and the PCS members themselves are DECLARED by ONE helper for every
runtime-module type, `Lowering/Roslyn/ObjectComputerEmit.cs` (the program class, and a CLASS-ID's instance and
factory classes: a class with a PCS or a CHARACTER CLASSIFICATION needs it on its emitted
methods; a method's classification is an activation LOCAL, a program's a field assigned in its prologue).
No public runtime surface takes a raw `ushort[]` or a concrete arm (`CobolCollationTests`' drift test).

```csharp
// Runtime/Values/Text/CobolCollation.cs — the members every arm answers
public abstract class CobolCollation
{
    public abstract int  Compare(string? left, string? right);   // each arm applies ITS operand rule (pad / trim)
    public bool ThruMember(string? read, string? lo, string? hi); // §2023:14.7.8, ONE implementation, on the base
    public abstract int  Weight(char c);        // ORD; the locale arm materializes (§4.4.5)
    public abstract int  PositionCount { get; }
    public abstract int  CharAt(long position);
    public abstract char HighValue { get; }     // §2023:8.3.3.6.4 GR6
    public abstract char LowValue  { get; }     // §2023:8.3.3.6.4 GR7
}
class LiteralPhraseCollation : CobolCollation { … }          // the ALPHABET literal-phrase table (sparse)
sealed class AlphanumericCollation : LiteralPhraseCollation { … }
sealed class NationalCollation     : LiteralPhraseCollation { … }   // its FOR NATIONAL twin
sealed class LocaleCollation       : CobolCollation { … }    // the LOCALE phrase — the derived engine
// the NATIVE sequence: no object — CobolString.Compare(l, r, pad) and null in every optional slot
```

Compile side, the twin (`Model/Binding/Model/`): one `AlphabetDef` describes an alphabet of either class (§4.4.2). It is the
value type of the alphabet map, the type of the program collating sequence, of the SORT/MERGE sequences and of
`FileModel.PrimeKeyCollation`/`AlternateKeyCollations`. Its `LocaleCollatingSpec` holds the `LocaleRef` (current = the
current locale at each use), and it exposes `HighValue`/`LowValue`,
so the figurative constants and `ConcatFolder` fold at compile time (§4.4.4).

⚠ `LiteralPhraseCollation.Weight` answers from a table for the codes up to the highest one the alphabet names and by a
closed form above it. Both are the one rule for the characters the alphabet does not name (§2023:12.3.7.4 GR7 k3); the
class's doc comment holds the justification, and a change to one is a change to the other.

#### 4.4.2 Where a locale collating sequence comes from

`ALPHABET alphabet-name-1 [FOR ALPHANUMERIC] IS LOCALE [locale-name-2]` (§2023:12.3.7.2 figure) and the
`FOR NATIONAL` twin. Rules:

- Table 6 (§2023:12.3.7.4 GR7) row `LOCALE` has a **`Y` in the collating-sequence column and a blank in the coded
  character set column** (`--check` OK on the table row `| LOCALE |  | Y |`). A locale alphabet is therefore
  **not** a coded character set: naming it in `CODE-SET`, in `SYMBOLIC CHARACTERS … IN`, or in `CLASS … IN` is
  a syntax-rule violation. §2023:12.3.7.3 SR16g and SR17d say so explicitly — "*Alphabet-name-3 shall not reference
  an alphabet specified with the LOCALE phrase*" and the SR17d twin for alphabet-name-4 (both `--check` OK).
  `AlphabetDef` answers both columns of Table 6: `CodedSet` is null for a locale alphabet, and
  `HasCollatingSequence` is false for UTF-8 and UTF-16, which are the opposite case. The two SR checks read `CodedSet`.
- §2023:12.3.7.3 SR24 (`--check` OK): "*Locale-name-2 shall be a locale-name defined by the LOCALE clause*".
  ⛔ **locale-name-2 is a FORWARD reference in every conforming program**: the §2023:12.3.7.2 format prints
  alphabet-name-clause BEFORE the LOCALE clause, and §2023:5.2.1 (`--check` OK) requires "*the sequence given in the
  general format*". So the SPECIAL-NAMES binder resolves it in DEPENDENCY order, not source order: the walk binds
  every clause that references no paragraph name (LOCALE among them), then every ALPHABET clause, then CLASS /
  SYMBOLIC CHARACTERS and the OBJECT-COMPUTER clauses (`SpecialNamesBinder.BindSpecialNames`; ALPHABET is not bound in source order, so a format order is never refused with COBOL1664).
- §2023:12.3.7.4 GR7e (`--check` OK): "*When the LOCALE phrase is specified, the collating sequence identified is
  defined by the locale referenced by locale-name-2 when specified, otherwise by the locale that is current at
  the time the collating sequence is used at runtime*" — i.e. the alphabet holds a `LocaleRef`, and a
  `LocaleRef.Current` alphabet is re-resolved **at each use**, not once.
- §2023:12.3.6.4 GR11 (`--check` OK): "*When alphabet-name-1 or alphabet-name-2, or both, is associated with a
  locale, locale category LC_COLLATE is used to carry out these comparisons*"; GR12 repeats the
  "specific-locale-else-current-at-use" rule (`--check` OK).

An alphabet of either class is one record (its two arms are the table and the locale):

```csharp
public sealed record LocaleCollatingSpec(LocaleRef Locale, string? IncompatibleRule, string? MissingRule);
public sealed record AlphabetDef(CodedSetClass Class, CollatingTable? Table, LocaleCollatingSpec? Locale, string Phrase,
    bool HasCollatingSequence = true, ImplementorCodeName? CodeName = null, bool Incomplete = false);
```

**⚖ DETERMINATION L5 — one sequence serves both classes.** §2023:8.8.4.2.7 (`--check` OK): "*If the locale does not
specify a distinct alphanumeric collating sequence, class alphanumeric and alphabetic operands are mapped to
their corresponding representation in the national character set for purposes of comparison; the correspondence
between alphanumeric characters and national characters is defined by the implementor*", and §2023:8.2.1 requires
such a locale to define a national sequence covering every display character (`--check` OK). On the D-N1
substrate the alphanumeric and national repertoires are the *same* 65,536 UTF-16 code units, so the
implementor correspondence is the **identity**, and the derived collation of a locale is a single sequence serving
both classes. This is the implementor-defined correspondence §2023:8.8.4.2.7 asks for; nothing else in
the design branches on it.

#### 4.4.3 The comparison itself

```csharp
// Runtime/Values/Text/LocaleCollation.cs — the comparison, reduced to its rules
public sealed class LocaleCollation : CobolCollation             // a null tag = the current locale at each use (GR7e)
{
    public static LocaleCollation Current { get; }                    // the `IS LOCALE` phrase without a locale-name
    public Collator Resolve();                                        // EC-LOCALE-MISSING for a named, unavailable locale
    public override int Compare(string? left, string? right)
    {
        var a = TrimForLocale(left.AsSpan()); var b = TrimForLocale(right.AsSpan());   // §2023:8.8.4.2.11 sentence 1 — no padding
        if (!Collator.IsWellFormed(a) || !Collator.IsWellFormed(b))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.LocaleIncompatible, …);   // L6
        return Resolve().Compare(a, b);                               // sentence 2 — the derived CLDR/UCA engine
    }
}
```

`RunUnit.Locale` is the `LocaleState` of §4.3.
The locale vocabulary the value library and the locale facts name (`LocaleCategory`, `LocaleCategorySet`,
`LocaleIdentification`) is declared below values, in `Runtime/Globalization/`, so naming a category or normalizing a tag reaches
no control-layer type; `LocaleCollation` asks the run unit for its current locale and to raise a condition
(DESIGN-architecture-review §8.3 (7)).

- "*Two zero-length operands are equal*" (§2023:8.8.4.2.11 sentence 2's tail) falls out: both trim to `""`.
- ⚠ Note the **all-spaces ⇒ one space** clause is not the same as `TrimEnd`: `"    "` becomes `" "`, not `""`.
  A test checks the three cases (`""`, `"   "`, `"a  "`) because this is the sentence most likely to be
  "simplified" into a plain trim.
- **⚖ DETERMINATION L6 — `EC-LOCALE-INCOMPATIBLE` (§2023:8.8.4.2.11 sentence 3).** The derived table assigns an
  explicit or UTS #10 Table 16 implicit weight to EVERY well-formed code point —
  assigned, unassigned and noncharacter alike (U+FFFE/U+FFFF carry CLDR's explicit minimum/maximum) — so the one
  operand "the locale does not define a collating sequence for" is ill-formed UTF-16: an **unpaired surrogate**.
  That sets the fatal EC-LOCALE-INCOMPATIBLE; the comparison still returns a deterministic order (the lone unit is
  walked as its own code point). Documented under §2023:4.2.7 and shown by
  `CobolCollationTests.LocaleArm_UnpairedSurrogate_SetsEcLocaleIncompatible`, which fires it.
- **⚖ DETERMINATION L11 — the algorithm "associated with LC_COLLATE" (§2023:8.8.4.2.11 sentence 2).** The locale's
  CLDR collation at its CLDR defaults: the locale's tailoring over the root table at TERTIARY strength with
  NON-IGNORABLE variables (case and accents distinguish; punctuation weighs at level 1) — what ICU/CLDR give a
  locale's default `strcoll`-style comparison. The four-level ISO/IEC 14651 default ordering (variables shifted to
  level 4) is what STANDARD-COMPARE provides (§4.9). Documented under §2023:4.2.7; shown by the `pb101_alphabet_locale_pcs`
  golden and `CobolCollationTests`.

#### 4.4.4 HIGH-VALUE / LOW-VALUE under a locale-based sequence

§2023:8.3.3.6.4 GR6/GR7 (both `--check` OK) make these **run-time** values under a locale-based PCS.
`LocaleCollation.HighValue`/`LowValue` are read from the materialized order vector of §4.4.5 (the highest-coded
member of the last rank, the lowest-coded of the first) — and under EVERY CLDR/UCA table they are U+FFFF (CLDR gives
it the maximum primary) and U+0000 (completely ignorable), which is why the compile-time twin `AlphabetDef.HighValue`
/`LowValue` can still fold the figurative constants for a locale PCS (`FigurativeConstants`, `ConcatFolder`) without a
run-time call. A tailoring cannot outrank U+FFFF (a tailored primary is bounded by the engine's weight domain).

⚠ Two honest limits, both documented:
- The rules say "*the character, or multiple-character combination*". A multiple-character combination cannot
  be the value of a one-character figurative constant in this compiler's typed model; Wise Owl COBOL returns a
  single character. Recorded as an implementor determination with the §2023:4.2.7 duty.
- Ties (characters at equal primary/secondary/tertiary weight) are broken by **code unit**, ascending, so the
  result is stable — §2023:15.15.4 RV2 imposes exactly that stability duty on the sibling CHAR function: "*for a
  given implementation, collating sequence, and ordinal position, every invocation of the CHAR function shall
  return the same character*" (`--check` OK).

#### 4.4.5 `CHAR` / `ORD` over a locale-based sequence

§2023:15.15.4 RV1 and §2023:15.70.4 RV1 define both over the alphanumeric **program collating sequence** (both
`--check` OK), and §2023:15.15.3 AR2 bounds CHAR's argument by "*the number of positions*" in it (`--check` OK).
A locale collation is an algorithm, not a position table — so the positions must be *materialized*.

**⚖ DETERMINATION L7.** `LocaleCollation` lazily builds, once per resolved `Collator` (process-wide
cache), a 65,536-entry order vector: every native code unit's `CollationKey` under the collator, sorted (ties by
code unit, per §4.4.4). `ORD` returns the rank + 1; `CHAR` inverts it; `PositionCount` is the number of **distinct**
ranks — characters the locale collates equally share a position, which is precisely the case §2023:15.15.4 RV2
anticipates, and the "first character defined" tie rule resolves to the lowest-coded member of the equal-weight
group (the only "definition order" a locale has). ~65 k key builds + one sort, executed at most once per collator,
and only for a program that references ORD/CHAR (or HIGH-/LOW-VALUE at run time) under a locale PCS.

#### 4.4.6 The other collation consumers

- **SORT / MERGE `COLLATING SEQUENCE`** naming a locale alphabet: §2023:14.6.6 GR5 (`--check` OK) — LC_COLLATE of the
  associated locale, and "*A locale switch during execution of a SORT or MERGE statement has no effect on the
  processing of that SORT or MERGE statement*". `BoundSort`/`BoundMerge`/`BoundTableSort.Collating` carry
  a `SortCollation` PAIR — §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 determine an ALPHANUMERIC and a NATIONAL sequence
  separately, and each KEY takes the one its class names — and the emitter passes the matching
  carrier (`__COLLATE` / `__COLLATE_NAT`, or an inline `LocaleCollation`/table for a statement alphabet). A key of
  class numeric or boolean takes NEITHER carrier: GR5 names no sequence for those classes. Both sequences are
  snapshotted at statement start by `CobolSort.Init(name, keys, collation, national)` (`CobolCollation.Snapshot`),
  which also takes the statement's key descriptors, because the bounded sort-merge store orders a run whenever the
  release phase fills its memory limit (`SortWork` holds the keys and both snapshots for the whole
  statement), so a SET LOCALE issued from an INPUT/OUTPUT PROCEDURE cannot move either sequence mid-sort; the store records
  that a snapshot was TAKEN rather than inferring it from a non-null sequence, because the native order is a
  legitimate snapshot value.
- **Indexed-file keys.** §2023:A.3 item 41 (`--check` OK) makes a locale-defined collating sequence for indexed
  primary/alternate keys **processor-dependent**: "*The capability of specifying a collating sequence for
  primary and alternate keys of an indexed file where the alphabet specified in the COLLATING SEQUENCE clause
  is defined in the SPECIAL-NAMES paragraph with the LOCALE phrase or with literals is dependent on the
  capabilities of the processor*". ⚖ **DETERMINATION L8:** Wise Owl COBOL *does* provide it — the index is an
  in-process ordered structure keyed by `CobolCollation`, so a locale key ordering costs nothing extra — and
  makes the order what §2023:12.4.5.7.4 GR1 says it is (`--check` OK): "*Each collating sequence is a fixed file
  attribute*". `FileConnector.Open` calls `FreezeOpenSequences` first, and the indexed connector freezes each key's
  declared sequence with `CobolCollation.Snapshot` (bound to the locale current at the OPEN and pinned to ONE
  collator), before §2023:14.9.27.4 GR10 compares the declared attributes with the file's: a creating OPEN records that
  order's fingerprint, an OPEN of an existing file while a locale of a different order is current is the attribute
  conflict '39', and a mid-file `SET LOCALE LC_COLLATE` does not re-order an open file (golden
  `pb3331_locale_key_sequence_fixed_at_open`). The keyed store engine's tree
  takes its key order from the same frozen sequence.
  **The locale conditions are the input-output statement's own**, never an exception that leaves the connector: §2023:9.1.13.1 sets
  the I-O status before any exception processing procedure. `FileConnector.RequireOpenSequences` resolves every frozen
  sequence before the attribute comparison, so EC-LOCALE-MISSING is the OPEN's ('30') and no later statement's; the frozen
  sequence is `CobolCollation.KeyOrderSnapshot`, whose comparisons set no condition, because a search meets stored keys the
  statement does not name; and `IndexedConnector.KeyUnordered` asks EC-LOCALE-INCOMPATIBLE of the statement's own key once,
  before the search ('9A'). Each is reported by `SetIoCondition` with its name, and the statement's after-verb hook raises it
  (`StatementRaiseDeclarations.KeySequenceRaise`, `ExceptionCatalog.KeySequenceMaskNames`). The outcomes are the determination
  D-KEY-LOCALE (`docs/conformance/3/D-KEY-LOCALE.md`).

### 4.5 Character classification (A.4.9 items 6, 7, 13)

**The clause.** §2023:12.3.6.2's `CHARACTER CLASSIFICATION` clause takes `locale-phrase-1` (alphanumeric) and
`locale-phrase-2` (national), each one of `locale-name-n | LOCALE | SYSTEM-DEFAULT | USER-DEFAULT`, optionally
under `FOR ALPHANUMERIC` / `FOR NATIONAL`. §2023:12.3.6.3 SR3 (`--check` OK): "*Locale-name-1 and locale-name-2
shall be locale names defined in the SPECIAL-NAMES paragraph*".

§2023:12.3.6.4 GR5 gives the eight initial-classification cases (a/b `--check` OK as representatives): a named
locale, `LOCALE` (= the current locale), `SYSTEM-DEFAULT`, `USER-DEFAULT`, or absent (= the coded character
set). GR6 (`--check` OK) supplies the inherited/absent default; GR7 names the two consumers — "*the uppercase
and lowercase mappings of characters for the UPPER-CASE and LOWER-CASE intrinsic functions*" and "*the
classification of characters for class tests ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, and for the class
test specifying an alphabet-name that is associated with a locale…*" (both `--check` OK); GR8 (`--check` OK)
routes it to category **LC_CTYPE**. §2023:14.6.6 GR2 (`--check` OK) restates it at runtime-element activation.

**The grammar.** `objectComputerParagraph` is an optional computer-name and `objectComputerClause*`
(`Core/CobolEnvironment.g4`). The loop is the general format's: §2023:12.3.6.2's outer bracket **encloses choice
indicators**, and §2023:5.2.6.4 (`--check` OK) makes the alternatives specifiable "*in any order*", each at most
once. The `ClauseCardinalities` row reports a repeat (COBOL2104); the grammar cannot, and must not try.
computer-name-1 is optional (§2023:12.3.6.4 GR3, `--check` OK).
`CLASSIFICATION` is a §2023:8.9 **context-sensitive** word ("OBJECT-COMPUTER paragraph"), so it is matched by text and
is not in `reserved-words.json`, like the LC_ words.

The COBOL-85 clauses are clauses of the same grammar: MEMORY SIZE and SEGMENT-LIMIT in `objectComputerClause`, WITH
DEBUGGING MODE (`debuggingModeClause`) in `sourceComputerParagraph`. Each has its edition gate as a typed visit in
`EnvironmentConstructGate` (`memory-size-removed-2002`, `segment-limit-removed-2002`, `debugging-mode-removed-2014`), and
`ConfigurationSlice.DebuggingModeDeclared` decides the USE FOR DEBUGGING posture. The `character-classification-2002`
construct row gates the CLASSIFICATION clause (§6).

**The three consumers.**

- `UPPER-CASE` / `LOWER-CASE` **with** a LOCALE phrase (§2023:15.57.4 RV2 / §2023:15.97.4 RV2, both `--check` OK) → LC_CTYPE
  of the named locale.
- The same functions **without** one (§2023:15.57.4 RV3, `--check` OK) → LC_CTYPE of the classification locale
  established by `CHARACTER CLASSIFICATION`, if any; else §2023:15.57.4 RV4 (`--check` OK) — "*When a locale is not
  in effect, the implementor defines the correspondence*", which is the invariant mapping documented in
  `docs/conformance/3/D-CASE-MAPPING.md`.
- The **class tests** `ALPHABETIC`, `ALPHABETIC-LOWER`, `ALPHABETIC-UPPER` (§2023:12.3.6.4 GR7b) are
  classification-aware: `char.IsLetter`/`IsUpper`/`IsLower` are Unicode-wide and locale-independent, so under a
  classification locale they route to the culture's `TextInfo` round-trip test (`c` is upper iff
  `ToLower(c) != c`), matching POSIX `isupper` semantics for the tailored letters (Turkish dotted/dotless I,
  Azeri).

**⚖ DETERMINATION L9 — case mapping is SIMPLE (per-code-unit), and that is conforming.** §2023:15.57.4 RV5
(`--check` OK) admits a returned string "*longer or shorter than argument-1*" when the correspondence is not
one-to-one. .NET's `TextInfo.ToUpper`/`ToLower` are **simple** maps: `ß` is unchanged, never expanded to `SS`.
That is not a shortfall: §2023:8.2.1 requires locale categories to be "*as specified in ISO/IEC 9945:2009, Clause
7*" with implementations free to differ "*provided that logically-equivalent functionality is supported*"
(`--check` OK), and ISO 9945's LC_CTYPE `toupper`/`tolower` are themselves strictly per-character maps. So
under Wise Owl COBOL's LC_CTYPE the correspondence is always one-to-one and §2023:15.57.4 RV5's second sentence is
vacuously satisfied — documented under §2023:4.2.7, and shown by a Turkish-I golden that proves the *tailoring*
is live (`LOWER-CASE("I" LOCALE tr)` → `ı`, U+0131, witnessed by `FUNCTION ORD`, never by the console echo).

**The realization.** The clause binds to a `ClassificationSpec(LocalePhrase?
Alphanumeric, LocalePhrase? National)` in the unit's configuration (`ResolveClassification` after the SPECIAL-NAMES walk —
the locale-names resolve through the ONE undeclared-locale-name diagnostic, COBOL1664; inherited by contained
units through the configuration inheritance, §2023:12.3.6.4 GR1); `LocalePhrase(LocalePhraseKind Kind, LocaleSymbol?
Symbol)` carries `Named | Current | SystemDefault | UserDefault` (`Runtime/Globalization/LocalePhraseKind`). **The
classification is RESOLVED AT EACH ACTIVATION of the module** (§2023:12.3.6.4 GR8 "effective with the initial state of
the runtime modules"; §2023:14.6.6 GR2 "on activation of a runtime element"): the `__Activate` prologue
(`DispatchEmitter`) assigns the per-module field `__CLASSIFY = CharacterClassification.Resolve(kind, tag, kind, tag)`
(`Runtime/Globalization/CharacterClassification.cs` — a pair of `LocaleFacts?`, `None` when the unit has no clause),
so `LOCALE` is the locale current at THAT activation and a later `SET LOCALE LC_CTYPE` does not move it (golden
`pb64t5_case_locale_phrase`: INNER vs OUTER-2). The consumers: `IntrinsicRenderer` renders `UPPER-CASE` /
`LOWER-CASE` as `CobolLocale.UpperCase(s, "tag")` with a LOCALE phrase (r2 — `BoundIntrinsicCall.Locale`, bound by
`BindCaseFunctionWithLocale`, the 2014 construct row `case-function-locale-phrase-2014`), as `CobolLocale.UpperCase(s,
__CLASSIFY.For(national))` in a module with a classification (r3), and as the plain invariant
`TextFunctions.UpperCase` otherwise (r4);
`ConditionRenderer` appends `, __CLASSIFY.For(national)` to the three class tests, whose `CobolClass.IsAlphabetic(s,
LocaleFacts?)` overloads classify a Unicode LETTER per LC_CTYPE (POSIX `alpha` — **no space**: §2023:8.8.4.4.4 GR3 b1 names
only LC_CTYPE's alphabetic characters where b2 names space explicitly; documented in CONFORMANCE.md §4 LOCALE) and the
case round-trip for `-UPPER` / `-LOWER`. **The ONE §2023:8.2.1 gate is `LocaleFacts.Require(category, operation, rule)`**
— every consumer asks it AT USE: an UNAVAILABLE locale (a declared name no environment provides — L1 makes that a
run-time fact) raises EC-LOCALE-MISSING and the coded character set's behavior stands when checking is off; an
available locale without culture data raises EC-LOCALE-INVALID; the LOCALE functions (`CobolLocale.Facts`) ride the
same gate, each citing its own rule. `EC-LOCALE-INVALID` checking therefore rides EVERY statement of a module with a
classification (a class test is not an intrinsic-bearing statement — `StatementRaiseDeclarations`). §2023:8.8.4.4.3 SR2: a class condition
naming a LOCALE alphabet of either class is COBOL1669 (`SpecialNamesBinder.IsLocaleAlphabet`, the one predicate — §2023:12.3.7.3
SR16g / SR17d and CODE-SET's §2023:13.18.13.3 SR1/SR2 are checked where those phrases bind; the class condition
with a CODED-character-set alphabet-name is GR3 a). Goldens `conformance:cases/8.8.4.4-Simple-class-condition/pb64t5_character_classification`,
`pb64t5_case_locale_phrase` (accepted from 2014), `conformance:cases/8.8.4.4-Simple-class-condition/pb64t5_classification_unavailable`; negatives `pb64t5-*` (four); construct
rows `character-classification-2002` / `case-function-locale-phrase-2014`.

### 4.6 Monetary editing — `PICTURE` format 2 and the NUMVAL-C family (A.4.9 items 8, 12)

**Format** (§2023:13.18.40.2, `--check` OK):
`{PICTURE|PIC} IS character-string-1 LOCALE [ IS locale-name-1 ] SIZE IS integer-1`.

Syntax rules, all `--check` OK: §2023:13.18.40.3 SR32 — not in / under a `CONSTANT RECORD` item; SR33 —
character-string-1 shall contain at least one `Z` or `9`; SR34 — each of `+`, `.`, the currency symbol at most
once; SR35 — 1..31 digit positions; SR36 — the currency symbol and `+` only left of the decimal point
position; SR37 — "*Locale-name-1 shall be specified in the LOCALE clause in the SPECIAL-NAMES paragraph*".
Plus the two SIGN-clause prohibitions, one per data-description context: §2023:13.16.3 SR19 and §2023:13.17.3 SR9, both
"*If the LOCALE phrase of the PICTURE clause is specified, the SIGN clause shall not be specified*"
(both `--check` OK).

Editing rules (**§2023:13.18.40.5**, all `--check` OK):
GR9 LC_MONETARY supplies the currency symbol's position/length/characters; GR10 `BLANK WHEN ZERO` takes
precedence over locale editing; GR11 named-else-current locale; GR12 separators and group sizes from
LC_MONETARY; GR13 `+` ⇒ the sign representation comes from the locale; GR14 the **hypothetical data item**
algorithm — align on the decimal point, apply grouping and separators, then move into the SIZE-declared item:
larger ⇒ right-justified with space fill; smaller ⇒ **truncate on the left**, and "*If any truncated character
is neither a zero nor a space caused by a suppressed zero, the EC-LOCALE-SIZE exception condition is set to
exist*"; GR15 `Z` suppression with space replacement.

**Data model.** A format-2 item's **size in character positions is `integer-1`**, not the picture's width —
"*the picture character string is not an indication of the field size needed to hold the edited item*"
(Annex D's programmer guidance). So `PicInfo.LocaleEdit` is a `LocaleEditSpec(LocaleRef Locale, int Size, string Picture)`,
the item's length is `Size`, and its category is numeric-edited. Type equivalence follows §2023:8.5.3.1 GR2 (`--check` OK)
and §2023:14.8.2.3.2 rule 2 (`--check` OK): two such items match only if they "*specify the same SIZE phrase*" and
either both omit locale-name or both name the **same external identification**, compared as written (DETERMINATION L1,
item 3).

**Runtime.** `CobolLocaleEdit.Format` (the unscaled value, its scale, the picture, the locale tag or null for the current
locale, and the size) implements GR14 exactly, and `DeEdit` inverts it. It sits **beside** `CobolEdit`, not inside it: `CobolEdit`'s
mask is a 1:1 character map, and locale editing has no fixed mask (the currency string can be multi-character
and can precede or follow). One shared helper — the LC_MONETARY field snapshot — serves both this and the
NUMVAL-C family, so the mapping table (§8) is written once.

**NUMVAL-C / TEST-NUMVAL-C with LOCALE** (§2023:15.68.3 AR5, `--check` OK on r5a and on r5b.2 "*Usage national
representation of locale fields is used for purposes of matching argument-1*"; §2023:15.94.3 AR1 imports the whole
rule set, `--check` OK) are the **inverse** of the same table: recognize a currency string matching
`currency_symbol` or the first three characters of `int_curr_symbol` per `p_cs_precedes`/`n_cs_precedes`;
recognize signs per `positive_sign`/`negative_sign` and `p_sign_posn`/`n_sign_posn`; separators per
`mon_decimal_point`/`mon_thousands_sep`/`mon_grouping` — the group SIZES are enforced (r5b.6, `--check` OK:
"*in accordance with locale fields mon_thousands_sep and mon_grouping*"): no separator, or one at
EVERY `mon_grouping` position, checked as a PREFIX at each character so TEST-NUMVAL-C's position is the first
character no grouped completion admits. The size list has ONE reader, `MonetaryFacts.GroupSize` (the POSIX
last-size repetition and trailing-0 stop), with `GroupingAdmits` (the scan: prefix or whole) and `GroupingIsExact`
(the format-2 de-edit: every position, exactly what the edit writes) over it; the edit's own separator placement
walks the same `GroupSize`, and `MonetaryFactsTests` checks all three against .NET's independent `N0` group-size
rendering for every host culture. Argument-1 is compared under DETERMINATION L12's ONE per-character fold
(`LocaleFacts.TryFoldLocaleChar`, the same fold that normalizes every snapshot string): the scan runs over
`LocaleFacts.NormalizeLocaleText(text, out origins)`, so a Cf character in the argument is ignorable and
U+00A0/U+202F/U+2009 is a space wherever a space is admitted, and each position is mapped back to its ordinal in
the original argument; `NumvalCLocaleScanTests.EveryHostCulture_RecognizesItsOwnFormattedCurrencyString`
holds every host culture's own `ToString("C")` to it. §2023:15.68.4 RV3 (`--check` OK) fixes the sign of the
result under the LOCALE keyword. `ANYCASE` under LOCALE folds through the **LC_CTYPE** correspondence of the
same locale (§2023:15.68.3 AR5b.3's second paragraph), which is why §4.5's case mapping must be reachable from here
— one mechanism, two callers.

### 4.7 Locale date and time (A.4.9 items 3, 4, 5)

Formats (§2023:15.52.2 / §2023:15.53.2 / §2023:15.54.2, all `--check` OK): `FUNCTION LOCALE-DATE ( argument-1
[ locale-name-1 ] )`, and the two time twins.

| Rule | LOCALE-DATE | LOCALE-TIME | LOCALE-TIME-FROM-SECONDS |
|---|---|---|---|
| argument-1 class/length | alphanumeric or national, **8** positions (§2023:15.52.3 AR1) | alphanumeric or national, **6** positions (§2023:15.53.3 AR1) | numeric, **standard numeric time form** (§2023:15.54.3 AR1) |
| argument-1 value | CURRENT-DATE positions 1–8, valid per that function (§2023:15.52.3 AR2) | CURRENT-DATE positions 9–14 (§2023:15.53.3 AR2) with hours **00–24** and seconds **00–99** (§2023:15.53.3 r3a/b) | "*a numeric value representing seconds past midnight*" (§2023:15.5.5) |
| locale-name-1 | §2023:15.52.3 AR3 | §2023:15.53.3 AR4 | §2023:15.54.3 AR2 |
| result | `d_fmt` (§2023:15.52.4 RV2) | `t_fmt` (§2023:15.53.4 RV2) | `t_fmt` (§2023:15.54.4 RV2) |
| length | "*depends on the format indicated in the locale*" (§2023:15.52.4 RV3) | §2023:15.53.4 RV3 | §2023:15.54.4 RV3 |

(Every cell's clause `--check`ed.)

Five consequences:

1. **Argument-1 of the two string functions is a STRING, not an integer.** §2023:15.6's Table 21 row confirms
   (`| LOCALE-COMPARE | Alph1 or Anum1 or Nat1, … | Anum |`, `--check` OK). The argument schema of
   LOCALE-DATE/-TIME (`IntrinsicSig.Schema`) types argument-1 a string (not an integer, which is an Annex-D reading the standard does not support), so an integer literal
   (`FUNCTION LOCALE-TIME(120000)`) is refused, as §2023:15.53.3 AR1 requires.
2. **The 00–24 / 00–99 ranges are this clause's own** — wider than CURRENT-DATE's — so LOCALE-TIME has its own range
   pair and no CURRENT-DATE validator serves it. LOCALE-TIME-FROM-SECONDS is screened by the exact `Int128` comparison
   against 86 400 that every standard numeric time form uses (`NumericTimeForm.SecondsOutOfStandardFormFor`, citing §2023:7.3.17).
3. **The result length is run-time-determined**: it is the length of the string the function returns, which needs no
   member of `IntrinsicResultRule`. The
   receiving context governs: a MOVE truncates/pads per §2023:14.9.25, and a reference-modification of the result
   is bounded at run time (inventory rows `RV-15.52.4-3`, `RV-15.53.4-3` and `RV-15.54.4-3`).
4. **A rejected argument-1 substitutes ONE SPACE, not a zero-length value**. The three
   functions' argument rules can fail at run time (an invalid date, a malformed or out-of-range time, a
   value outside standard numeric time form), and §2023:15.3 AR14 hands the result of the reference to
   the implementor when EC-ARGUMENT-FUNCTION checking is off. **The determination is not made here** —
   it is `docs/CONFORMANCE.md` row `DOC-A.1-90`, which settles the class by asking what determines the
   returned LENGTH. Consequence 3 above is exactly why these three are NOT in that row's zero-length
   class: the length depends on the LOCALE (§2023:15.52.4 / §2023:15.53.4 / §2023:15.54.4 RV3), which the
   rejection of argument-1 leaves intact, so the row's general "spaces" clause governs — one space,
   on §2023:15.30.3 RV1's answer for an alphanumeric function whose length is content-derived and whose
   content is absent, since L10's culture patterns fix no width once the value is gone. The four guards
   read `CobolLocale.LocaleSubstitutePositions` and raise-and-substitute in one expression
   (`ArgumentExceptions.ArgumentErrorSpaces`); `conformance:cases/A.1-Implementor-defined-language-element-list/pb470_locale_argument_substitute` and its 2002 twin are
   the witnesses, and they read the reference DIRECTLY because §2023:14.6.8.5 makes a MOVE unable to tell
   the two answers apart — which is how a wrong one can survive.
5. **The current locale is the one identified before the arguments are evaluated.** Item identification of a
   function-identifier runs "1) locale identification 2) function evaluation" (§2002:14.5.4; §2023:14.6.4), and the
   arguments are evaluated within step 2, so a function written without locale-name-1 uses the locale current
   before its arguments run, whatever an argument's function activation switches it to (§2002:14.5.6 items 3 and 9).
   `BoundIntrinsicCall.CurrentLocaleCategory` is the one list of the functions this governs and of the category each
   reads: LOCALE-COMPARE (§4.8), the three date and time functions, and NUMVAL-C and TEST-NUMVAL-C with the LOCALE
   keyword and no locale-name (§2023:15.68.3 AR5a). Where an argument activates a function, `IntrinsicBinder.HoldLocale`,
   asked at the one point every bound function passes, saves the locale into a data-pointer temporary ahead of that
   activation (`BoundSaveLocale`) and the call reads its category from the save (`BoundIntrinsicCall.HeldLocale`,
   `CobolLocale.HeldTag`); otherwise the runtime reads the current locale at the call, which is then the same locale.
   Not governed, because the text gives each its own time: the case functions' character classification (the activation
   of the runtime element, §2023:14.6.6 GR2), the collating functions under an alphabet of the current locale ("the
   locale current at the time the collating sequence is used at runtime", §2023:12.3.6.4 GR12) and the editing and
   de-editing of a LOCALE picture (§2023:14.6.6 GR6). Witnesses: `cases/14.6-Execution/pb7609-locale-identified-before-arguments`
   and `pb7990-numval-c-locale-identified-before-argument`.

**⚖ DETERMINATION L10 — `d_fmt` and `t_fmt`.** ISO 9945's `d_fmt` is the culture's short date and `t_fmt` its
`%H:%M:%S` time. Wise Owl COBOL maps `d_fmt` → `CultureInfo.DateTimeFormat.ShortDatePattern` and `t_fmt` →
`LongTimePattern` (the pattern that carries seconds; `ShortTimePattern` omits them, and §2023:15.53.4 RV2 requires
"*hours, minutes, and seconds*"). Documented under §2023:4.2.7. `LOCALE-TIME-FROM-SECONDS` additionally honours
D.31.4.5's NOTE that it "*recognizes and processes argument values representing precision to the nanosecond*"
by carrying the fractional part into the formatted value when the argument's scale is nonzero — Annex D is
informative, so this is a determination, not a rule. **L12/L13:** every string the rendering emits
(separators, AM/PM designators, era, day and month names, the fraction's decimal point) is normalized by the one
`NormalizeLocaleText`, not only the pattern, and the year, month and day rendered are the GREGORIAN date argument-1
names, never the culture's default calendar; both are `TimeFacts`' job (CONFORMANCE.md §4 LOCALE).

### 4.8 `LOCALE-COMPARE` (A.4.9 item 2)

Format `FUNCTION LOCALE-COMPARE ( argument-1 argument-2 [ locale-name-1 ] )` (§2023:15.51.2, `--check` OK).
Argument rules (`--check` OK): r1/r2 class alphabetic, alphanumeric or national; **r3 the two may differ**;
r4 locale-name-1 associated with a locale in SPECIAL-NAMES. Returned-value rules (`--check` OK): r1 mixed
classes with one national ⇒ the other is converted to national; r2 the trailing-space truncation (identical to
§2023:8.8.4.2.11 sentence 1); r3 named-else-current locale, `EC-LOCALE-MISSING` if unavailable; r4 cultural
ordering; r5 the result is `'='`, `'<'` or `'>'`; r6 length 1.

The whole function is therefore **`LocaleCollation.Compare` plus a sign-to-character map** — the same code
path as a locale-based relation condition. If it is written as a second comparison implementation, the two
will drift; the design requires it to call the §4.4.3 method.

⚠ **The third argument is a NAME, not an operand.** The class screen of an intrinsic's arguments is driven from its
argument schema, whose classes describe data classes; a locale-name has no class. The function's ONE argument schema
(`IntrinsicSig.Schema`) declares the position `ArgClass.LocaleName`, a NAME class
(`ArgSchema.NonOperandArgumentKinds`) that `LocaleFunctionBinder.BindLocaleFunction` resolves in the locale symbol
table instead of binding an expression; `ArgSchema.At` counts the operands before it and the binder asks
`ArgSchema.HasLocaleName` / `OperandCount`.

### 4.9 `STANDARD-COMPARE` and the `ORDER TABLE` clause (A.4.9 item 11 / A.3 item 25)

Format `FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] )` (§2023:15.85.2).
This is **not** locale-driven — §2023:15.85.3 AR5 (`--check` OK): ordering-name-1 "*shall be associated with a
cultural ordering table in the ORDER TABLE clause of the SPECIAL-NAMES paragraph … If ordering-name-1 is not
specified, the default ordering table 'ISO 14651_2020_TABLE1' described in Annex A of ISO/IEC 14651:2020 shall
be used*". §2023:15.85.4 RV2 (`--check` OK) sets `EC-ORDER-NOT-SUPPORTED` when the table or level is unavailable.
§2023:A.3 item 25 (`--check` OK) makes the whole trio "*dependent upon an implementation of ISO/IEC 14651:2020*"
and says "*The implementor need not accept the syntax or set the EC-ORDER-NOT-SUPPORTED exception condition to
exist when support for ISO/IEC 14651:2020 is not provided*".

It shares exactly two things with the locale feature: the result-character contract (r6/r7, identical to
§2023:15.51.4 RV5/r6) and the trailing-space truncation (r4). Everything else is a separate table facility. The
design:

- `ORDER TABLE ordering-name-1 IS literal-9` joins `specialNameEntry` (§2023:12.3.7.2 figure); literal-9 is
  alphanumeric or national (SR10) and ordering-name-1 "*may be specified only in the STANDARD-COMPARE
  intrinsic function*" (§2023:12.3.7.3 SR9).
- argument-4 is the ordering **level**; absent ⇒ "*the highest level defined in the ordering table*"
  (§2023:15.85.4 RV1).
- **⚖ OWNER DECISION (Q4) — Unicode CLDR + UCA as the base implementation, realized (the
  owner's collation guidance) by Wise Owl COBOL's OWN derived engine.** Each edition names its own default ordering table, and the
  runtime holds one per name (`Collation/DefaultOrderingTable.cs`): `ISO14651_2002_TABLE1` (§2002:15.69.2 AR4) has
  the weights of the DUCET of UCA 3.1.1, `ISO14651_2010_TABLE1` (§2014:15.79.2 AR5) those of UCA 6.0.0, and `ISO 14651_2020_TABLE1`
  (§2023:15.85.3 AR5) those of UCA 13.0.0, the versions UTS #10 pairs with those editions of ISO/IEC 14651 (`docs/conformance/3/D-ORDERING-TABLES.md`).
  One generator (`scripts/collation/generate-collation-table.py`) derives them and the CLDR root from the versioned Unicode files under
  `data/unicode/`, in one format that one reader decodes; an edition added later is one more row of the generator's `TABLES` and of
  `DefaultOrderingTable.All`. The TABLE NAME is the only selector at run time: the binder gives an omitted ordering-name-1 the name
  of the compiled edition's default, so a compiled program keeps its order whatever edition calls it. The tables are compared under
  the ISO/IEC 14651 DEFAULT treatment (`CollationOptions.Standard`): four levels, variable characters (space, punctuation, and
  symbols other than currency signs) ignored through level 3 and weighed at level 4 (UTS #10 "shifted", `MaxVariable.Ducet`). In a
  DUCET table that set is the table's own marking; in the CLDR root, whose own marking covers space and punctuation only, it is the
  DUCET's of the same version, which gives `+ < = ^ ~ |` the treatment of `-`, and `$` a primary weight.
 The ordering LEVEL (argument-4: 1 primary, 2 secondary, 3
  tertiary, 4 the full four-level ordering) is `CollationEngine.OrderingAtLevel(table, n)` — a `Collator` at that
  strength; absent, level 4 (§2023:15.85.4 RV1: "the highest level defined in the ordering table"); 0 or > 4 is
  `EC-ORDER-NOT-SUPPORTED` (r2). `ORDER TABLE ordering-name-1 IS literal-9` (§2023:12.3.7.2 — ONE clause, the last of the
  paragraph; §2023:12.3.7.4 GR17: "*The implementor specifies the allowable content of literal-9*") is resolved by
  `LocaleCollationResolver.TryGetOrderingTable`: a name `DefaultOrderingTable.TryGet` knows, compared case-insensitively with spaces and
  underscores ignored (§2023:15.85.3 AR5 writes a space, §2023:12.3.7.4 NOTE 5 and the NOTE of §2014:12.3.6.3 GR17 an underscore) → that
  table, at every edition, the literal-9 content being free in each (§2002:12.2.6.3 GR17, §2014:12.3.6.3 GR17); as an implementor
  extension a CLDR locale tag → that locale's tailoring over the root table (a locale .NET recognizes but no
  tailoring file → the root order); anything else → `EC-ORDER-NOT-SUPPORTED` at the reference (§2023:15.85.4 RV2), the
  binder warning at compile time that the literal will never resolve. The literal is a compile-time constant, so its resolution is memoized per literal (and forgotten with the locales by `ClearLocaleCache`) and each (table, level) collator is built once: a STANDARD-COMPARE call re-resolves nothing. Trailing spaces truncate per r4 (the same
  `TrimForLocale` as §4.4.3); the national conversion of r3 is the identity on the D-N1 substrate; the result is
  `"<"`, `"="`, `">"` (r6/r7). Every derived table stays a Unicode-licensed derivation — never a hand-vendored ISO
  file. The conformance statement Wise Owl COBOL makes, VERBATIM:
  **"Implements collation behavior consistent with ISO/IEC 14651 through derived tables and CLDR/UCA data."**

### 4.10 Exceptions

Six conditions, all registered with the fatalities §2023:14.6.13.1.6's table gives (five rows `--check`ed
individually). Their **raise sites**, which the claim requires (the relief of §2023:14.6.13.1.1 is for elements that are not implemented):

| Condition | Raised from | Clause |
|---|---|---|
| `EC-LOCALE-MISSING` | locale resolution fails, at every consumer; for an indexed file's key sequence, at the OPEN | §2023:8.2.1; §2023:14.9.39.4 GR24; §2023:15.51.4 RV3; §2023:15.52.4 RV1; §2023:15.53.4 RV1; §2023:15.54.4 RV1; §2023:15.68.3 AR5a |
| `EC-LOCALE-INVALID` | resolved culture lacks the category data the operation needs | §2023:8.2.1 |
| `EC-LOCALE-INVALID-PTR` | `SET LOCALE cats TO p` where p is not a live saved-locale handle | §2023:14.9.39.4 GR21 |
| `EC-LOCALE-INCOMPATIBLE` | locale comparison over an operand the collation does not order (DETERMINATION L6); for a record key, the statement that names it | §2023:8.8.4.2.11 |
| `EC-LOCALE-SIZE` | format-2 editing truncates a significant character | §2023:13.18.40.5 GR14b |
| `EC-LOCALE-IMP` | reserved; no Wise Owl COBOL use — documented as such | §2023:14.6.13.1.6 |

Each is raised at its site through the run unit's exception state,
`RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.…, …)`, which sets the condition when checking for it is on.
Every one but `EC-LOCALE-IMP` has a test that **observes** it, because a registered condition that nothing raises reads as
coverage and is none (§10).

---

## 5. The grammar

| File | Rules |
|---|---|
| `Core/CobolEnvironment.g4` | `localeClause` (§4.1), `orderTableClause` (§4.9), `alphabetLocalePhrase` in `alphabetDefinition` (both classes, §4.4.2), `characterClassificationClause` / `classificationForPhrase` / `localePhrase` in `objectComputerParagraph` (§4.5) |
| `Core/CobolProcedure.g4` | `setLocaleStatement` / `setLocaleSource` (§4.3) |
| `Core/CobolData.g4` | `pictureLocalePhrase` in `pictureClause`: `LOCALE (IS? locale-name-1)? SIZE IS? integer-1` (§4.6) |

LOCALE has no token of its own: every arm is recognized by text, through predicates of
`Frontend/Parsing/LocalePredicates.cs` and the parser base's word lookahead.

⚠ **Repetition arity.** Each loop points at a printed
`…` or at choice indicators: `objectComputerClause*` ← §2023:12.3.6.2's choice-indicator bracket; the categories of
`setLocaleStatement`
← §2023:14.9.39.2 format 11's choice-indicator brace; the LOCALE clause's own repetition ← the `…` printed after
the clause in §2023:12.3.7.2. No loop is there for convenience.

---

## 6. Edition gating

The whole facility is **COBOL-2002+**:

- `LOCALE`, `USER-DEFAULT`, `SYSTEM-DEFAULT` are reserved from 2002 in `reserved-words.json`
  (`r85:false, r2002:true, …`, provenance "added 2002"), so at `--std 85` the clause words are ordinary user
  words and `SPECIAL-NAMES. LOCALE IS FOO.` parses as an implementor-switch entry.
  That '85 reading is excluded by the predicate's SHAPE test (the token after
  LOCALE must be a word — not IS / ON / OFF), and `LOCALE FR IS "fr_FR"` has NO '85 reading at all, so
  `localeClauseAhead()` is not edition-gated: the clause is recognized at every edition and the ONE
  construct gate (`special-names-locale-2002`, `EnvironmentConstructGate.CheckLocaleClause`) answers below 2002 with the explanatory
  introduction diagnostic instead of a parse error at the clause's literal. Likewise `SET LOCALE LC_… TO x` (the
  LC_ words carry an underscore, not an '85 word character) and `SET p TO LOCALE …` are recognized everywhere;
  only `SET LOCALE USER-DEFAULT TO x` — a legal '85 Format-1 SET of two receivers — keeps its edition gate.
- The catalog windows `LOCALE-COMPARE`/`-DATE`/`-TIME` at 2002 and `LOCALE-TIME-FROM-SECONDS` at
  2014. Each window is its edition's own new-function list: §2002:F.2 item 78 names LOCALE-COMPARE, LOCALE-DATE and
  LOCALE-TIME, and §2014:E.2 item 13 names LOCALE-TIME-FROM-SECONDS (`tests/version-matrix/intrinsic-introductions.json`,
  held by `IntrinsicIntroductionDriftTests`).

The `constructs/` rows (`tests/version-matrix/constructs/`; each row's sample is compiled at every edition):

| id | introduced in | construct |
|---|---|---|
| `special-names-locale-2002` | 2002 | the LOCALE clause, §2023:12.3.7.2 / §2023:12.3.7.4 GR5 |
| `alphabet-locale-2002` | 2002 | the LOCALE phrase of ALPHABET, §2023:12.3.7.4 GR7 e |
| `order-table-2002` | 2002 | the ORDER TABLE clause, §2023:12.3.7.2 |
| `character-classification-2002` | 2002 | §2023:12.3.6.2 / §2023:12.3.6.4 GR5 |
| `picture-locale-format2-2002` | 2002 | §2023:13.18.40.2 format 2 |
| `set-locale-2002` | 2002 | §2023:14.9.39.2 format 11 |
| `set-save-locale-2002` | 2002 | §2023:14.9.39.2 format 12 |
| `locale-functions-2002` | 2002 | LOCALE-COMPARE, LOCALE-DATE, LOCALE-TIME |
| `standard-compare-2002` | 2002 | STANDARD-COMPARE |
| `numval-c-locale-phrase-2002` | 2002 | the LOCALE keyword of NUMVAL-C / TEST-NUMVAL-C |
| `numval-c-anycase-keyword-2002` | 2002 | their ANYCASE keyword |
| `case-function-locale-phrase-2014` | 2014 | the LOCALE phrase of LOWER-CASE / UPPER-CASE |
| `locale-time-from-seconds-2014` | 2014 | LOCALE-TIME-FROM-SECONDS |

---

## 7. Diagnostics

Each rule has one code, whatever the site; the message names the site and its clause.

| Rule | Code |
|---|---|
| (a) locale-name not declared in a SPECIAL-NAMES LOCALE clause (§2023:12.3.6.3 SR3 / §2023:12.3.7.3 SR24 / §2023:13.18.40.3 SR37 / §2023:14.9.39.3 SR26 / §2023:15.51.3 AR4 …) | **COBOL1664** `locale-name-undeclared` (`SpecialNamesBinder.ResolveLocaleName`) |
| (b) duplicate locale-name in SPECIAL-NAMES | **COBOL4250** `special-name-declared-twice` |
| (c) `SET LOCALE` names a category more than once (§2023:5.2.6.4 "each at most once"), a non-category word, or USER-DEFAULT beside a category | **COBOL1666** `set-locale-categories` |
| (d) `SET LOCALE USER-DEFAULT TO SYSTEM-DEFAULT`/`USER-DEFAULT` — SR25 requires identifier-10 or locale-name-1 | **COBOL1667** `set-locale-user-default-source` |
| (e) identifier-10/-11 is not category data-pointer (§2023:14.9.39.3 SR27/SR28) | **COBOL1668** `set-locale-pointer-category` |
| — the LOCALE clause's literal-4 violating SR10/SR11 | the ONE SPECIAL-NAMES text-literal rule (COBOL5987, COBOL5988), shared with ORDER TABLE's literal-9 |
| (f) format-2 PICTURE violates SR32–SR36 / Table 11 / EDITING-beside-LOCALE (one code, sub-rule named) | **COBOL1673** `picture-locale-format2` (`LocaleEditedPicture.AnalyzeLocaleEdited`; SR32 in `CheckConstantRecordSubtreesPass`) |
| (g) `SIGN` clause with a LOCALE PICTURE phrase (§2023:13.16.3 SR19; §2023:13.17.3 SR9 is the screen description entry's twin, which the screen section's binder owns; §2023:13.15.3 has NO report-writer twin, so the pair is legal there) | **COBOL1674** `sign-clause-with-locale-picture` |
| (h) an alphabet defined `IS LOCALE` used where a **coded character set** is required (§2023:8.8.4.4.3 SR2; §2023:12.3.7.3 SR16g/SR17d; §2023:13.18.13.3 SR1/SR2; Table 6) | **COBOL1669** `locale-alphabet-not-a-charset`, at the class condition (`SpecialNamesBinder.IsLocaleAlphabet`, both alphabet classes) and at the SYMBOLIC CHARACTERS / CLASS `IN` phrases and CODE-SET, which share one resolver |
| (i) `CHARACTER CLASSIFICATION` / `PROGRAM COLLATING SEQUENCE` specified twice in one OBJECT-COMPUTER paragraph | **COBOL2104** `choice-alternative-repeated` (the `ClauseCardinalities` OBJECT-COMPUTER row) |
| (j) an ORDER TABLE literal that names no ordering table (a warning; the reference sets `EC-ORDER-NOT-SUPPORTED`) | **COBOL1662** `order-table-unresolved` |
| (k) a STANDARD-COMPARE argument that §2023:15.85.3 does not allow | **COBOL1663** `standard-compare-argument` |

---

## 8. The .NET mapping and its documented limits (§2023:4.2.7 deliverable)

`LocaleFacts` is the ONE place a culture's data is read. Every row is an implementor determination,
documented in `docs/CONFORMANCE.md` §4 LOCALE.

| ISO 9945 category / field | COBOL use | .NET carrier | Documented limit |
|---|---|---|---|
| LC_COLLATE | §2023:8.8.4.2.11, LOCALE-COMPARE, PCS, SORT/MERGE, ORD/CHAR | none: the derived CLDR/UCA engine (§4.4) | — |
| LC_CTYPE | class tests, UPPER-/LOWER-CASE | `CultureInfo.TextInfo` | **Simple (1:1) mapping only** — DETERMINATION L9 (`LocaleFacts.TextInfo`; the class tests are POSIX `alpha`/`upper`/`lower` over Unicode letters, space excluded) |
| LC_MONETARY `currency_symbol` | PICTURE fmt-2, NUMVAL-C | `NumberFormatInfo.CurrencySymbol` | — |
| … `int_curr_symbol` | NUMVAL-C matching | `RegionInfo.ISOCurrencySymbol` | .NET has no separator character for the international form; Wise Owl COBOL uses the 3-letter code plus one space, and §2023:15.68.3 AR5b.3 only ever matches "*the first three characters*" |
| … `mon_decimal_point` / `mon_thousands_sep` | separators | `CurrencyDecimalSeparator` / `CurrencyGroupSeparator` | — |
| … `mon_grouping` | group sizes | `CurrencyGroupSizes` | — |
| … `frac_digits` | fraction digits | `CurrencyDecimalDigits` | — |
| … `int_frac_digits` | international form | **no .NET carrier** | Wise Owl COBOL uses `CurrencyDecimalDigits` for both; a documented limit |
| … `positive_sign` / `negative_sign` | sign strings | `PositiveSign` / `NegativeSign` | — |
| … `p_cs_precedes`, `n_cs_precedes`, `p_sign_posn`, `n_sign_posn` | placement | derived from `CurrencyPositivePattern` (4 values) and `CurrencyNegativePattern` (17 values, 0–16) | A **derived** pattern→triple table, never hand-maintained (see below) |
| LC_TIME `d_fmt` / `t_fmt` | LOCALE-DATE / -TIME | `ShortDatePattern` / `LongTimePattern` | DETERMINATIONS L10, L12, L13 (`TimeFacts`, the LC_TIME snapshot beside `MonetaryFacts`: `TimeFacts.FormatDate` / `FormatTime` render `d_fmt` / `t_fmt` over their tokens, since hour 24 / seconds 99 / a fraction exceed a `DateTime`, and every separator, designator, name, era and decimal point they emit has passed `LocaleFacts.NormalizeLocaleText`; the date is the Gregorian date argument-1 names) |
| LC_MESSAGES, LC_NUMERIC | settable and queryable only | stored slots | §2023:8.2.1: "*not used directly by COBOL; however, the ability to set and query these locale categories is provided*" (`--check` OK) |

**The pattern→placement tables are DERIVED AT RUNTIME, not written and not build-time-generated**: a build-time source
generator would bake the BUILD host's
`NumberFormatInfo` semantics into the assembly and could never fail on the RUN host.
`MonetaryPlacement`'s static initializer PROBES every pattern value the running .NET accepts — the range is
DISCOVERED, never hard-coded: this runtime accepts SEVENTEEN `CurrencyNegativePattern` values (0–16; the
documented 0–15 is false — luy-KE uses 16) — and derives each pattern's
(`cs_precedes`, `sep_by_space`, `sign_posn`) convention by a round-trip against the ONE POSIX renderer,
THROWING when no convention reproduces a layout. `sep_by_space` is load-bearing (9 of the 17 negative
patterns need it nonzero; `$ -n` and `n- $` exist only at sep 2); the POSITIVE pattern carries NO sign slot,
so `p_sign_posn` = 1 is an explicit determination (never mirrored — the invariant's `n_sign_posn` is 0).
A picture without the currency symbol includes no currency string (§2023:13.18.40.4 GR18), and `sep_by_space` is
defined relative to that string, so `MonetaryPlacement.ForPicture` drops every space it would write, the one between the
sign and the value included (pattern 16, `$- n`): the edited data is the digits and the sign alone, right justified.
`MonetaryFactsTests` asserts, for every specific culture on the host (≥400 asserted
examined), that Wise Owl COBOL's format-2 edit produces the same *placement shape* as `value.ToString("C",
culture)`, and that the derived range equals the runtime's accepted maximum — the assertion that would have
caught pattern 16 and will catch a 17. ⚠ The test builds its picture FROM the culture's `frac_digits` so the
two digit strings are comparable — a TEST-CONSTRUCTION choice, not a rule: §2023:13.18.40.5 GR12 hands the locale
only the separators and group sizes, and NO editing rule reads `frac_digits`.

**Two limits of the host's culture data:**

1. **Invariant globalization mode** (`InvariantGlobalization=true`, or the equivalent runtime switch) collapses
   every culture to the invariant one. LC_COLLATE is unaffected — it is Wise Owl COBOL's own engine, never
   `CompareInfo` — but LC_CTYPE / LC_MONETARY / LC_TIME are .NET culture data: `LocaleFacts` probes for the mode
   once (`LocaleFacts.InvariantMode`) and, if set, every non-root locale's culture data is INCOMPLETE
   (`HasCultureData` false) ⇒ **`EC-LOCALE-INVALID`** at an operation that needs it (§2023:8.2.1 "invalid or
   incomplete"), the invariant content standing when checking is off — the honest answer §2023:8.2.1 provides for.
2. **ICU version skew** across hosts changes the culture data (a currency string, a date pattern), never an order: the
   collation tables are the runtime's own, so a comparison gives one answer on every host. A test of culture data
   compares with the host's own rendering (`MonetaryFactsTests`) or with values that are stable across versions.

---

## 9. GnuCOBOL survey, per latitude point

**Method.** The evidence is GnuCOBOL's own test suite, whose cases both compilers are run on (the verdicts are in
`tests/external/gnucobol-verdict-baseline.tsv`), and the verdicts of the conformance suite's cases
(`conformance-suite/baselines/gnucobol/`). Agreement with GnuCOBOL is no evidence of conformance; it shows what the
interoperable reading is where the standard leaves a choice.

| Latitude point | GnuCOBOL's own cases | Bearing on this design |
|---|---|---|
| `LOCALE-COMPARE` | `run_functions:1883`, accepted by both. It pins the **one-character** results: `("A","B") = "<"`, `("B","A") = ">"`, `("A","A") = "="`. | Confirms §2023:15.51.4 RV5's contract as the interoperable one. The case never uses the locale-name arm. |
| `LOCALE-DATE` | `run_functions:1913`, accepted by both; it asserts only `X NOT = SPACES` for `"19630302"` into `PIC X(32)`. | Argument-1 is a **string** in the interoperable reading too. No format is pinned, so it is no evidence on the `d_fmt` mapping — DETERMINATION L10 stands on its own. |
| `LOCALE-TIME` | `run_functions:1939`, accepted by both; `"233012"`, same non-blank assertion. | Same. |
| `LOCALE-TIME-FROM-SECONDS` | `run_functions:1965`, accepted by both; integer `33012`. | Confirms the numeric argument-1 of §2023:15.54.3 r1. |
| `STANDARD-COMPARE`; the SPECIAL-NAMES `LOCALE` clause; `SET LOCALE`; `PICTURE` format 2; `CHARACTER CLASSIFICATION`; `LOCALE` on NUMVAL-C | none | The design follows the standard alone. DETERMINATION L1 reads the POSIX spelling of a locale name because it is what a C library's locale is called. |

⛔ GnuCOBOL's sources are GPL and are never read or copied; its test programs are fetched on demand
(`scripts/fetch-gnucobol-tests.ps1`) and are not in this repository.

---

## 10. What the tests hold

**T-A · Suite cases** (`conformance-suite/cases/`), each naming the reading it excludes:
- `pb64t1_locale_declare` — a LOCALE clause with both branches (`external-locale-name` and `literal-4`)
  and a program that uses each; excludes a second spelling rule (DETERMINATION L1: `fr_FR` ≡ `"fr_FR.UTF-8"` ≡
  `fr-FR`).
- `pb64t4_locale_functions` — the four locale functions under a pinned locale: LOCALE-COMPARE over pairs whose order
  **differs** between the root and a tailored locale, which excludes an ordinal comparison, the trailing-space rule, and the
  current locale after a SET LOCALE. The cases under `15.51`–`15.54` take the rules one by one.
- `pb101_alphabet_locale_pcs`, `alphabet_of_the_current_locale`, `program_sequence_of_a_locale` — a locale alphabet as the
  PROGRAM COLLATING SEQUENCE; exclude a sequence that silently stays native, and one resolved once where
  §2023:12.3.7.4 GR7e requires per-use.
- `pb64t1_set_locale_categories` (+ negative `pb64t1-set-locale-duplicate-category`) — several categories in one SET, in any
  order, and a category written twice; excludes a scalar-category model.
- `pb64t1_save_restore_locale`, `pb64t1_ec_locale_missing`, `pb64t1_sort_locale_snapshot` — format 12 then format 11 through
  the pointer, an unavailable locale, and a locale switch during a SORT.
- `pb64t6_locale_edit_rules`, `pb64t6_locale_size_ec`, `pb64t6_locale_edit_dpc`, `pb64t6_picture_locale_smoke` — format-2 editing:
  grouping and suppression, `BLANK WHEN ZERO` precedence (GR10), the result larger than SIZE with EC-LOCALE-SIZE, and
  DECIMAL-POINT IS COMMA; the negatives `pb64t6-picture-locale-syntax`, `pb64t6-picture-locale-constant-record` and
  `pb64t6-picture-locale-sign`.
- `pb64t5_case_locale_phrase` — `LOWER-CASE("I" LOCALE TR)` and `UPPER-CASE("i" LOCALE TR)`, witnessed by
  `FUNCTION ORD` (U+0131 / U+0130); excludes an invariant fold wearing a locale argument — plus `CLASSIFICATION IS
  LOCALE` resolved at the container's vs the CALLed contained program's activation, and the PLAIN program's r4 arm.
- `pb64t5_character_classification` — `CHARACTER CLASSIFICATION IS TR` **without** a LOCALE phrase on the function, and
  the class tests (the dotless ı alphabetic; space NOT alphabetic under a classification; -UPPER / -LOWER);
  excludes a classification the program silently ignores.
- `pb64t5_classification_unavailable` — a DECLARED, UNAVAILABLE classification locale: checking off → the
  coded character set's behavior; `>>TURN EC-LOCALE-MISSING CHECKING ON` → the class test and the case
  function each raise at use, the statement interrupted; excludes a classification that silently falls back.
- `pb64t5-classification-twice` (negative) — the at-most-once rule of the OBJECT-COMPUTER clauses (COBOL2104).
- `pb64t5-class-condition-locale-alphabet` (negative) — `IF X IS a` where `a IS LOCALE` (either class; §2023:8.8.4.4.3
  SR2) is COBOL1669; excludes Table 6's blank coded-character-set column being ignored. The `SYMBOLIC CHARACTERS /
  CLASS … IN a` and CODE-SET siblings (§2023:12.3.7.3 SR16g / SR17d; §2023:13.18.13.3 SR1/SR2) raise the same code.

**T-B · Unit tests.** `CobolCollationTests` (the carrier: the operand rule, L6, L7, the drift test of §4.4.1),
`CobolLocaleTests` (the `LocaleFacts` mapping, the three date and time functions, `EC-LOCALE-INVALID` for a locale without
culture data), `LocaleStateTests` (category independence — §2023:14.6.6 GR3 — and the saved-locale handles), `LocaleTagTests`,
`NumvalCLocaleScanTests` and `StandardCompareTests`.

**T-C · Tables checked over a whole population.**
1. The construct rows of §6, each at every edition (`VersionMatrixTests`).
2. `LocaleTextNormalizationDriftTests`: every culture string a result can carry is normalized (L12).
3. `MonetaryFactsTests`: the derived placement tables against `ToString("C")` for every host culture (§8).

**T-D · Differential.** GnuCOBOL's four locale-function cases (§9). Its `LOCALE-DATE`/`-TIME`
cases assert only non-blankness, so agreement there is weak evidence — the *format* is held by T-A, not
by the differential.

**T-E · NIST.** The CCVS corpus contains no locale coverage; its programs hold the native collating path and the
OBJECT-COMPUTER grammar.

**T-F · Determinism.** The test harness sets `WISEOWL_COBOL_USER_LOCALE` and `WISEOWL_COBOL_SYSTEM_LOCALE` to `INVARIANT`
for every program it runs, and a test that needs another default passes it in `env`. A case that depends on a locale names it or
SETs it. Without the pin a case could pass on one machine and fail on another with a different regional setting.

---

## 12. What is implemented

The whole facility: the thirteen elements of A.4.9 (§2) and the rules it reaches into. `docs/conformance/4/LOCALE.md` is the
user's statement of the claim, and `LocaleDispositionTests` checks that the locale functions, the `LOCALE` phrases of the
intrinsic functions and STANDARD-COMPARE compile.
