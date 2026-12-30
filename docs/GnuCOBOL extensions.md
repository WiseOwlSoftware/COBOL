# GnuCOBOL extensions — constructs Wise Owl COBOL does not support

> **STATUS: LIVE, and NOT exhaustive.** The register of non-ISO constructs found by running the GnuCOBOL testsuite
> through Wise Owl COBOL (the external differential corpus). It exists so that support for one of them is a
> **deliberate decision** rather than an accident. Nothing here is scheduled: every row is outside ISO/IEC 1989.
> The nonstandard constructs the compiler does accept are in `docs/CONFORMANCE.md` §3.2.
>
> ⚖ **Licensing.** GnuCOBOL and its testsuite are GPL-3.0; this repository is under the Apache License 2.0. Their test SOURCE and
> EXPECTED OUTPUT are never reproduced here. Short factual group titles/keywords and case IDs are citable
> identification (owner decision). Descriptions below are our own words.

## THREE categories — classify before concluding

A construct we refuse falls into one of **three** buckets, and only the first belongs to this document.

| Bucket | What it means | Right response |
|---|---|---|
| **1. VENDOR EXTENSION** | Not in ISO at all — a GnuCOBOL/MF/IBM/ACU invention. | Belongs here. Refusing it is correct. Adopting it is a deliberate, optional choice. |
| **2. ISO OPTIONAL (Annex A.4), not claimed** | *Is* standard COBOL, in the A.4 optional-element list, and we do not claim support. | **NOT an extension.** Refusing it is the *conforming* posture (A.4.1: optional-element syntax is accepted only where support is claimed). Its home is `docs/CONFORMANCE.md` §5, which disposes of every A.4 module; A.4.10 is claimed in part and every other module whole. |
| **3. ISO MANDATORY, wrongly refused** | Standard, required, and we reject it. | **Our conformance bug.** Fix it. |

**A sharp check falls out of this:** if we refuse a construct belonging to an A.4 module that CONFORMANCE.md §5
marks **Claimed**, that is a red flag — a false conformance claim rather than a mere gap.

## How this register is produced

`scripts/gnucobol_differential.py` compiles every extracted case and buckets the outcome. The rows below come
from the `WE_REJECT_THEY_ACCEPT` bucket — programs GnuCOBOL accepts and we refuse. That bucket is **not** a bug
list: GnuCOBOL's default dialect is ISO **plus** its own extensions, and the suite pins vendor dialects
(`-std=mf/ibm/acu`) on ~90 further groups, so refusing those is *correct* behaviour for an ISO compiler. The
job of this document is to name what we refuse and why, so the residue that is genuinely ours can be separated
out and fixed.

Regenerate the evidence with:

```
python3 scripts/external_corpus.py ensure    # GPL corpus -> git-ignored tree (fetched when absent)
python3 scripts/gnucobol_differential.py     # -> report + the PER-CASE diff vs the committed baseline
```

The run ends with `=== DIFFERENTIAL: n PER-CASE FLIP(S) ===` against
`tests/external/gnucobol-verdict-baseline.tsv` (committed: `id⇥tier⇥verdict`, all three columns ours). **0 is
required**; a flip is named with its case ID and our first diagnostic. When a change legitimately moves a verdict,
regenerate with `--write-baseline` and attribute every changed row in that commit.

## Extension families

| # | Construct / family | What it is | Our behaviour | Why it is not ISO |
|---|---|---|---|---|
| 1 | `USAGE BINARY-INT`, `COMP-6` | A GnuCOBOL spelling of a 32-bit binary; an unsigned packed decimal with no sign nibble. | **COBOL5506** at `BINARY-INT`; **COBOL1941** at `COMP-6` | §2023:13.18.60.4 enumerates the standard usages; these are not among them |
| 2 | `ASSIGN EXTERNAL name` / `ASSIGN DYNAMIC name` in the file-control entry | GnuCOBOL file-assignment forms binding a file to an external/environment-supplied name | **COBOL5506** at the word | The ASSIGN clause of §2023:12.4.5 has `TO`/`USING` forms only |
| 3 | `EXTFH` external file handler callbacks | Third-party ISAM/file-handler interface (Micro Focus EXTFH ABI) | Not provided | An interop ABI, not a language feature |
| 4 | `CBL_*` system routines (`CBL_ERROR_PROC`, directory/file routines, …) | GnuCOBOL's built-in callable runtime library, reached by `CALL "CBL_…"` | The CALL compiles; the program is not found at run time, so ON EXCEPTION runs | A library its implementor supplies |
| 5 | `$SET`, `$DISPLAY`, `$IF` … (`$`-prefixed directives) | Micro-Focus-style directive syntax accepted by GnuCOBOL alongside ISO `>>` directives | Syntax error at `$` | ISO §2023:7.3 directives are `>>`-led |
| 6 | `ACCEPT OMITTED` | Accept with no receiving item (screen/keyboard wait) | **COBOL5506** at `OMITTED` | No format of §2023:14.9.1 has the word, the screen format (A.4.2) included |
| 7 | `LOCK MODE IS EXCLUSIVE` | A third lock mode beyond the ISO pair | **COBOL5506** at `EXCLUSIVE` | §2023:12.4.5.9 admits exactly `MANUAL` / `AUTOMATIC` |
| 8 | `DISPLAY … UPON ENVIRONMENT-NAME`, `ACCEPT … FROM ENVIRONMENT` | Read/write process environment variables | **COBOL0817** (UPON); **COBOL5506** (FROM) | Neither §2023:14.9.1 nor §2023:14.9.11 has the word; UPON takes a mnemonic-name (§2023:14.9.11.3 SR2) |
| 9 | Intrinsic functions outside clause 15 (`CONTENT-LENGTH`, `CURRENCY-SYMBOL`, `CONCATENATE`, …) | GnuCOBOL-supplied intrinsics. ISO's own function is `CONCAT`. | **COBOL1501**, which names the function | Absent from §2023:15.6 |
| 10 | `JSON GENERATE` / `JSON PARSE`, `XML GENERATE` / `XML PARSE` | Document-format serialization statements (IBM-originated) | **COBOL0313**, which names the word as one reserved for a nonstandard extension | In no edition of ISO/IEC 1989 |
| 11 | OSVS/IBM special registers: `CURRENT-DATE`, `TIME-OF-DAY`, `WHEN-COMPILED`, `LIN`, `COL` | Vendor special registers, gated in GnuCOBOL by `-std=ibm/osvs/mf` | **COBOL1543** for a name that is also an intrinsic function, **COBOL0901** for `COL` (an ISO reserved word), **COBOL1639** for the others | GnuCOBOL itself gates them behind a non-ISO `-std` |
| 12 | `CALL … BY VALUE literal SIZE IS n` | Explicit operand size on a BY VALUE argument | **COBOL5506** | No format of §2023:14.9.4 has a SIZE phrase on an argument |

## Maintenance

Add a row whenever the differential surfaces a construct we refuse that is not ISO, after adjudicating it against
`specs/ISO_COBOL_2023.md` with a cited §. A construct that proves to be ISO is a `kb/Work` note, not a row. Related:
`docs/CONFORMANCE.md` (what we claim), `docs/DOC_INDEX.md`.
