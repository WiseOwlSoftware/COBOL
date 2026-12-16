# Characterization corpus (rearchitecture Phase 0)

A **curated, one-per-family, tiny** COBOL corpus whose snapshots record the compiler's diagnostics and generated C#. It is
deliberately small and legible (NOT the NIST set) so a diff is human-readable and the run is fast. The snapshots were
seeded from the pre-refactor emitter; a change that alters no observable behavior leaves them unchanged.

## Layout
- `positive/*.cob` — programs expected to COMPILE. Exercised by both snapshot tests:
  - `DiagnosticSnapshotTests` — the WiseOwl COBOL diagnostic surface (a CheckOnly compile), snapshotted to
    `../WiseOwl.Cobol.Tests.Characterization/Snapshots/<name>.<edition>.diag.txt`.
  - `EmittedCSharpSnapshotTests` — the generated C#, snapshotted to `<name>.<edition>.g.cs.txt`.
- `negative/*.cob` — programs expected to FAIL with a diagnostic. Exercised by `DiagnosticSnapshotTests` only (they
  emit no C#).
- `<name>.std` sidecar (optional) — the ISO edition to compile at. **Default = 85** (the core edition). Feature
  programs that need a later edition carry a sidecar (e.g. `char_typedef.std` = `2002`).

## Families covered (positive)
MOVE (elementary / edited / figurative), group MOVE, arithmetic + ON SIZE ERROR, IF/EVALUATE + class/sign conditions,
PERFORM (TIMES / VARYING / out-of-line), OCCURS + subscript + INDEXED + SET + SEARCH, REDEFINES (Tier-A + Tier-B),
level-66 RENAMES, INSPECT / STRING / UNSTRING, INITIALIZE, intrinsic FUNCTION, CALL … USING, sequential file I/O, and a
weak TYPEDEF (2002). The NIST/conformance suites cover the deeper 2002+ feature surface; this corpus's job is broad,
tiny coverage of the emitter's shapes.

## Negatives
`char_neg_undef` (undefined data-name), `char_neg_typedef85` (a 2002 construct at `--std 85` → an edition-gate
diagnostic), `char_neg_pic` (`JUSTIFIED` on a numeric item — illegal per §2023:13.18.32.3 SR3).

## Re-seeding the snapshots
When a change intentionally alters emission or diagnostics, this rewrites the snapshots from the current compiler:
```
WISEOWL_COBOL_UPDATE_SNAPSHOTS=1 dotnet test tests/WiseOwl.Cobol.Tests.Characterization
```
Without that variable (CI never sets it) the tests only compare.
