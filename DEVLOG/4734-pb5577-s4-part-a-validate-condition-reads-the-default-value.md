## Entry 4734 — 2026-12-12 23:38 PST — PB5577 S4 (part): a VALIDATE condition reads the default value stage one established; PB6488 S4 (part one): the arithmetic verbs and the shared resultant screen cite each edition's own rule

### PB5577 S4 (part): a VALIDATE condition reads the default value stage one established

**Mechanism.** §2023:13.18.17.4 GR1 (§2002:13.16.16.3 GR1) makes "any subsequent reference to that data item during the execution of the
current VALIDATE statement" read the default value where stage one establishes one. The WHEN phrase of a content-validation entry (stage
three) and the INVALID clause (stage four) run after stage one. Until now a condition that read storage of the operand was refused with
COBOL7363, except a condition-name: its conditional variable is an implicit operand the reference walk leaves out, so it slipped past the
screen and read the content.

**Re-probe (base 6a105bdb6c, --std 2002).** `pb5577-validate-relation-reads-operand` was refused (COBOL7363). A condition-name probe
(`N PIC 9 DEFAULT 7` with `88 N-SEVEN VALUE 7`, `C PIC X INVALID WHEN N-SEVEN`, N holding "A") printed FORMAT only. Per GR1 N reads 7, so
C is invalid on relation: the program should print FORMAT and RELATION. It now does.

**Fix shape.** `ValidateDefaultReads.Substitute` rewrites each simple condition over every reference `ValidateBinder.ReadOf` answers with
a default: the reference reads its own temporary of the item's description, filled just ahead of the simple condition by `IF established(r)
MOVE default ELSE MOVE r` (`ValidateBinder.SelectionOf`, a `BoundUdfEvaluated` step). The branch's first shape expanded each simple condition
per reference, `(established(r) AND c[r := default]) OR (NOT established(r) AND c)`, which the branch review measured at 2^n copies: n=14
references emitted 11.7 MB of C# in 42 s; the selection emits 29.6 KB in 1.9 s. A reference reads the default only where the default can
differ from the content: a DEFAULT clause, an item with a format test, or a national group. The default values are one `ValidateDefault`
per element (`BoundValidate.Defaults`), filled once ahead of stage one and shared with stages two and three. The per-occurrence fill
inside stage one is gone. `UsageCollectionPass` now visits the relation conditions, which it had skipped. Still COBOL7363: a defaulted
reference in a subscript, a reference modifier's position or a function argument, and any reference when identifier-1 is a table element.

**Goldens.** `cases/13.18.17-DEFAULT/pb5577-validate-condition-reads-default` (2002, 2014, 2023; five runs, each expected value derived
from GR1 and GR3), `pb5577-validate-condition-reads-other-occurrence` (COBOL7363) and `pb5577-validate-condition-reads-default-below-2002`
(COBOL0900 at 85), and `pb5577-validate-condition-reads-many-defaults` (twenty defaulted references in one relation and in one FUNCTION
SUM argument list). `pb5577-validate-relation-reads-operand` is deleted because the program it refused is now built.

**Rows.** GR-13.18.17.4-1, GR-13.18.17.4-3, GR-13.18.31.4-3 and GR-13.18.63.4-27 re-witnessed (batch
`w20262475a-pb5577-s4-default-reads`, 4 rows changed, GAP 0 to 0). The verdicts stay DOCUMENTED-NON-SUPPORT while A.4.14 is Not claimed.

**Tests.** Conformance (`DisplayName~pb5577|validate|VALIDATE`, DeclinedFacility): Passed 221 of 221, each of the seven new
golden/refusal runs Passed in the trx. Unit (BinderMemberReaders, Validate, ThrowArmRatchet, DeclinedFacility and siblings): Passed 134 of 134.
RepoDrift (BackendContract, UnconvertedCSharp, TwoArmCite, DocComment): Passed 36 of 36.

### PB6488 S4 (part one): the arithmetic verbs and the shared resultant screen cite each edition's own rule

**Re-probe.** At the base, `ADD 1 TO A` with `A PIC X(4)` at `--std 2002` printed COBOL1675 citing `ISO §2023:14.9.2.3 SR2`, another edition's clause;
the same held for SUBTRACT, MULTIPLY, DIVIDE and COMPUTE at 2002 and 2014, and for the report writer's CONTROL, TYPE and SUM RESET operand screens.

**Fix.** `EditionRule`, the rule a shared screen receives as data, now takes four required arms (1985, 2023, 2002, 2014), so no caller can leave an
edition citing another's clause. Its 19 constructions name each edition's own syntax rule. The 18 two-arm `Cite`/`CiteRule` calls of
`ArithmeticBinder.cs` gain `y2002:`/`y2014:` arms, and its two plain `ISO §2023` format citations become four-arm calls. Every new locator was checked
with `cite.py --check` in its own edition; the clause map is in `kb/Work/PB6488/2026-12-12-s4-arithmetic-part.md`.
`TwoArmCiteRatchetDriftTests.Baseline` 428 to 409.

**Goldens.** Six WiseOwl refusals `pb6488-s4-*` (ADD at 2002 and 2014; SUBTRACT GIVING, MULTIPLY, DIVIDE GIVING and COMPUTE at 2002) expect the edition's own clause.

**Tests.** RepoDrift TwoArmCite 18/18; Unit (Arithmetic|Report|Compute) 990/990; Conformance (arithmetic and report clauses) 128/128; the six new refusals 6/6.

