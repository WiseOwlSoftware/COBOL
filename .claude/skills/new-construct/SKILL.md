---
name: new-construct
description: Adding or edition-gating a COBOL construct, grammar rule, or reserved word in WiseOwl COBOL - grammar fragment placement, the version predicate, the construct catalogue row, the edition-gate test sweep, and goldens.
---

> **Generic base:** `brent-tools:engineering-standards` and `brent-tools:variant-analysis`. This skill is the WiseOwl
> COBOL application.

# New construct

Grammar (`.g4`) changes need no owner approval; the gate's tests are the protection.

## Grammar placement

`python scripts/spec/drift_rules.py <path> …` lists the drift tests that govern a file and prints their rules.

Post-85 features go in a dedicated `Core/*.g4` fragment imported by the core grammar, with a minimal
`{isXXXX()}?`-gated hook alternative in the core rule they extend. Inlining post-85 rules into the COBOL-85 core caused
deterministic LL regressions in COBOL-85 class-condition tests in the first OO attempt.

**ANTLR takes the first matching alternative.** The more specific alternative goes first; better, splitting an
over-broad rule makes the ambiguity impossible. A `statement` alternative leads with a distinct token, not
`IDENTIFIER`: a verb-word that doubles as a user-word is a token plus a `cobolWord` name slot.

**Every name slot carries a classifying label** (`refDataReference1=dataReference`, `defProcedureName1=procedureName`,
`nnBoolean1=BOOLEAN`: a prefix `ref`/`qual`/`def`/`nn`/`name`, a name and an ordinal unique in the rule;
DESIGN-frontend-grammar.md section 3.17). `GrammarNameSlotDriftTests` computes the slots from the ATN and names any rule
whose slots and labels are not one for one; a test that reads the grammar's text reads it through `GrammarSource.Read`.

The shared parser regresses easily; small grammar increments make a regression easy to place.

Direction of travel: the target architecture is a superset grammar with the edition predicates removed, and edition
conformance one pass over the bound tree (`docs/rearchitecture/DESIGN-version-conformance-pipeline.md`).

`src/WiseOwl.Cobol.Frontend/Generated/` is a build output, gitignored. The build regenerates it from the `.g4`, and a
failed regeneration fails the build. `java` and `pwsh` are build prerequisites.

## Parser and emitter together

A parsed statement comes with its bound node, its emitter, and an end-to-end test of the output value. A construct that
parses and emits a no-op is worse than a compile error: the program runs and silently produces wrong results.

## The construct catalogue row

The row is the file `tests/version-matrix/constructs/<construct-id>.json` (one file per construct,
`scripts/spec/construct_store.py`; `pwsh scripts/gen-constructs.ps1` regenerates the views) with `introducedIn` /
`removedIn` / behavior variants and an embedded `source` that compiles clean at the introducing edition and produces
the gating diagnostic below it.

Every construct has two obligations: the per-edition behavior, and the correct diagnostic when the targeted edition
lacks or removed it. Diagnosing is half the product. `session_probe.py` prints the next free diagnostic code.

## The edition-gate sweep

Setting or raising `introducedIn` makes the compiler reject that construct below the new edition, which breaks every
existing test and golden that compiles it there. `VersionMatrixTests` passing does not show this: it checks only the
construct's own rows. The differential tests compile their source at edition 85 by default, so a differential test
using a 2002+ construct stops compiling.

The sweep, in the same change:
- `grep -rl "<CONSTRUCT SYNTAX>" tests/ conformance-suite/` finds both `tests/**/*.cs` and the suite's tests (their
  `accept` editions).
- Each hit compiling below the new edition moves to an edition at or above `introducedIn`.
- Its golden is re-baked; identical output shows the change preserved behavior.
- The orphaned old-edition golden is deleted; folder-level orphan detection does not catch a single stale file.

## Goldens and docs

NIST covers only COBOL-85, so a post-1985 feature's coverage is its conformance-suite test (layout in the `land-a-fix`
skill). Grammar docs describe the grammar as it is.
