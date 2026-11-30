## The program-pointer store relation is asked in one place, in the regime the passing mode selects

kb/Work PB6342 (R2 finding procedure-binding-6--duplication--f1#4). The data-pointer half of the restricted-pointer store
relation had one predicate (`StrongTypeModel.DataPointerStore`, PB2625). The program-pointer half was written three times:
`SetPointerBinder.PointerAssignmentReason`, the `SET ... TO ADDRESS OF PROGRAM` arm (`SetAddressBinder.BindSetProgramAddress`
and its `RestrictedReceiverNeedsPrototype` helper) and `PtrBinder.AddressConformanceReason`. The argument copy took no passing
mode and applied §2023:14.8.2.3.2 GR4b's both-or-neither rule to every mode.

**Re-probe (Debug build of this tree, `--std 2023`).** A nested program `PB6342C` with `01 F USAGE PROGRAM-POINTER` (unrestricted)
and `CALL "PB6342C" AS NESTED USING BY CONTENT ADDRESS OF PROGRAM PBT6342P` (a program-prototype in the REPOSITORY) was refused
COBOL1688 "one is a RESTRICTED program-pointer and the other is not restricted ...", and so was the BY VALUE spelling. By the
standard the argument conforms as `SET F TO ADDRESS OF PROGRAM PBT6342P` would (§2023:14.8.2.3.3 GR2), and SR22 of §2023:14.9.39.3
constrains only a restricted receiver, so both are legal. BY REFERENCE of the same pair stays refused (GR4b of §2023:14.8.2.3.2).

**Fix.** `PrototypeSignatures.ProgramPointerStore(regime, receiverPrototype, receiverSignature, senderPrototype, senderSignature)`
returns `None`, `ReceiverRestricted`, `SenderRestricted` or `SignaturesDiffer`. `ProgramPointerRegime.Set` is SR22 (an
unrestricted receiver meets no condition; a restricted receiver needs a restricted sender of the same signature) and
`ProgramPointerRegime.ByReference` adds the symmetric half. The three SET routes ask the Set regime; `AddressConformanceReason`
takes the `CobolPassMode` its two callers hold (`ParameterConformance.CheckArgument` passes `arg.Mode`; `OoBinder.OoBindInvocationArg`
derives it: the formal's BY VALUE, a written BY CONTENT, else BY REFERENCE) and its message names the clause of the regime it
asked. The predicate lives with the signature compare it needs (`PrototypeSignatures`; the Model layer reaching `CalleeSignature` was a new
Model-to-Binding edge the architecture ratchet refused). `StatementBinder.SignaturesDiffer` moved to `PrototypeSignatures.Differ` and every
caller (CallBinder, the SET binders, SymbolTable cref comments, DESIGN-external-repository) changed with it. The function-pointer
arms (SR20) keep their own rule, which asks only the signatures, and call `PrototypeSignatures.Differ`.

**Goldens.** Accepted from 2002: `pb6342_restricted_address_content_value_unrestricted_formal` (BY CONTENT and BY VALUE restricted
address to an unrestricted formal, and BY CONTENT to a restricted formal of the same signature). Refused, 2002/2014/2023:
`pb6342-call-content-unrestricted-address-restricted-formal` (SR22: restricted formal, unrestricted sender) and
`pb6342-call-by-reference-restricted-address-unrestricted-formal` (GR4b). `ProgramPointerStoreDriftTests` runs the
restricted/unrestricted matrix through both regimes and holds the four routes to the one predicate.

**Rows.** SR-14.9.39.3-22 and GR-14.8.2.3.3-2 were CONFORMS and keep their verdict; `closes_rows` is empty with the reason recorded.

**Gate.** `=== BUILD-LOCAL GATE: GREEN — Conformance 29,472/29,472 ran · Unit 43,101/43,101 ran · RepoDrift 253/253 ran · Characterization 37/37 ran` at 483fdb966d (run 000002-20261128T050053Z); the first gate (000001) was RED at preflight on ArchitectureEdgesDriftTests (a new Model-to-Binding edge), fixed by moving the predicate into PrototypeSignatures and ratcheting the fallen StatementBinder pair.

**Review findings answered (wave 20262216 group B, after the replay onto main fffe4ea635).** R1-1: the INVOKE route had no
witness, so two INVOKE goldens now carry it through §2023:14.9.23.3 SR5c:
`pb6342_invoke_restricted_address_content_value_unrestricted_formal`, accepted from 2002 (BY CONTENT and BY VALUE each print SET),
and `pb6342-invoke-by-reference-restricted-address-unrestricted-formal`, refused COBOL0828 at 2002/2014/2023. R1-2:
`AddressConformanceReason` cited COBOL-2023's clauses at every edition, so all six of its citations now go through
`EditionInfo.CiteRuleFrom2002`. At 2002 and 2014 the class-pointer paragraphs are unnumbered prose, so the message cites the
clause. `PointerArgumentCitationTests` pins both regimes at three editions. The addendum
`kb/Work/PB6342/2026-11-30-review-r1-findings.md` lists each citation.
