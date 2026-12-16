# PB5577: S5, VALIDATE-STATUS built, COBOL1708 retired, A.4.14 claimed Partial (2026-12-15)

This file stands beside the note (CLAUDE.md rule 8).
Branch `pb5577-validate-rest` (stacks on #2820). Spec: §2023:13.18.62 (§2014:13.18.62, §2002:13.16.60) and §2023:14.9.50.4 GR6e.

## Probes (built cobol of this branch)

| Program | --std | Observed | Expected from the spec |
|---|---|---|---|
| `pb5577-validate-status-stages` (ERROR, NO ERROR, ON FORMAT / CONTENT / RELATION, a table of statuses, a constant-name sender) | 2002, 2014, 2023 | `[A BADB CON E 2VV R]` / `[A OK          V VR]` / `[A BAD*************]` / `[***********E*2****]` | GR2 to GR8 of §2023:13.18.62.4, by hand |
| `pb5577-validate-status-annex-example` (Annex E.19.7.1) | 2002, 2023 | the annex's messages and status values, 8 lines | the annex example |
| `pb695-validate-status-no-when` (now positive) | 2002, 2023 | `[E   ]` | GR2a |
| `pb5577-validate-usage-format` (BINARY 9(3) = 1000, packed `X"12AC"`) | 2002, 2023 | `[E    ]` / `[ E   ]` | §2023:13.18.60.4 GR3, DOC-A.1-86 |
| VALIDATE `A` vs `T(2)` (statuses of other elements) | 2023 | only the named element's status changes | GR6 (identifier-2 not an element: unchanged) |
| VALIDATE `T(I)`, variable subscript | 2023 | `[*E*2]` | GR8 |
| 15 refusals (SR1 move, SR2 zero length, SR3 depending, SR4 not validated, SR5 to SR8, duplicate ON stage, VALIDATE SR3, DESTINATION SR2) | 2002, 2014, 2023 | COBOL0819 / COBOL9097 / COBOL4779 as filed in `wiseowl/diagnostics/` | each rule's text |
| a content-validation entry under CONSTANT RECORD (`pb5577-content-entry-under-constant-record`) | 2014, 2023 | COBOL2406; before this change it compiled clean | §2023:13.18.63.3 SR25 names format 5 |
| `01 X PIC X VALUE "A" IS VALID.` | 2023 | COBOL2167 | §2023:13.18.63.3 SR33 |
| VALIDATE-STATUS entry at `--std 85` | 85 | COBOL0900 alone (the clause's SR4 screen no longer adds COBOL9097) | the clause is no 1985 syntax |

Usage probes for DOC-A.1-86: BINARY 9(3) holding 1000 invalid, 16 valid; packed `X"12AC"` invalid, `X"999C"` valid; COMP-5, FLOAT (NaN
included) and BINARY-LONG UNSIGNED all-FF valid; display `"12A"` in S9(3) a valid overpunch. An unsigned packed `X"999D"` is accepted:
filed for adjudication in PB7235.

## Decisions

1. **Several identifier-2 are ORed.** GR2 and GR3 speak of "identifier-2" of the clause; a FOR phrase naming several items takes effect
   when any of them meets the condition. The alternative (all of them) has no text behind it.
2. **Statuses run after the exception conditions are raised.** GR6e lists the raises first and the VALIDATE-STATUS update after them;
   the indicators are complete before stage five starts either.
3. **The decline mechanism is deleted, not narrowed.** With VALIDATE-STATUS built no validation clause is declined, so
   `DeclinedFacilityPass`, COBOL1708 and the `PermissiveInert` descriptor parameter go; `EditionContext.Refuses` is the descriptor's
   severity. The grammar fragment is renamed `CobolValidation.g4` and its keyword facts kept in `ValidationGrammarDriftTests`.
4. **A.4.14 is claimed Partial, not Claimed.** Every element A.4.14 lists is implemented, but some legal shapes are still refused by
   name (COBOL7363), the same reading as A.4.8. PB7235 owns them; its four rows are PARTIAL. PB198, PB283 and PB375 had closed those
   rows as DOCUMENTED-NON-SUPPORT; their `closes_rows` no longer name them.
5. **The derived-verdict selector `validate-only` is deleted** and its 86 rows re-recorded from their tests (82 CONFORMS, 4 PARTIAL).
   Annex A.1 item 86 now arises and has a §7 determination (`DOC-A.1-86`); `audit_annex_a1.py` reads 188 of 188.
6. **The clause screens are not asked where the clauses are no syntax of the edition** (`ValidateBinder.ClausesAreSyntax`), as the
   VARYING screen already was not: at 85 a VALIDATE-STATUS entry drew COBOL9097 (SR4) beside the edition's COBOL0900.
7. **`EmitStatuses` and `Mark` join the unconverted-sites list**, under the decision in `2026-12-15-s4-edited-format.md`: the VALIDATE
   emitter is an unconverted family whose conditions come from text renderers.
