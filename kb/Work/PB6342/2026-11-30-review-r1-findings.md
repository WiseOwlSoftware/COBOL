# PB6342 addendum 2026-11-30: the branch review's two findings, answered (wave 20262216 group B)

The review of `worktree-agent-aa5a72e71536bbbed` at bcc5a025a2 found R1-1 (blocking) and R1-2 (lead). The branch was replayed onto
main fffe4ea635 in this wave and both are fixed at their root.

**R1-1, the INVOKE half had no witness.** `OoBinder.OoBindInvocationArg` derives the passing mode and hands it to
`PtrBinder.AddressConformanceReason`, but every golden was a CALL. Two INVOKE goldens now pin it, through §2023:14.9.23.3 SR5c
("The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items apply"):

- `conformance-suite/cases/14.9.23-INVOKE/pb6342_invoke_restricted_address_content_value_unrestricted_formal.cob` (+ `.out`),
  accepted from 2002: `INVOKE O "MC" USING BY CONTENT ADDRESS OF PROGRAM PBT6342I` and the BY VALUE twin through a BY VALUE formal
  each print `SET`. Had the mode been `Reference`, both would be refused and the leg would print nothing.
- `conformance-suite/cases/14.9.23-INVOKE/pb6342-invoke-by-reference-restricted-address-unrestricted-formal.cob`, refused
  COBOL0828 at 2002, 2014 and 2023 (§2023:14.8.2.3.2 GR4b).

**R1-2, the message cited COBOL-2023's clauses at every edition.** `PtrBinder.AddressConformanceReason` now cites the rule of the
edition in force through `EditionInfo.CiteRuleFrom2002`, all six of its citations (both category messages, the data-pointer
restriction message and both program-pointer regimes). COBOL-2002 and COBOL-2014 state the class-pointer paragraphs as unnumbered
prose of their clauses, so those clauses are cited: §2002:14.7.1.2.1 / §2014:14.8.1.2.1 (BY REFERENCE), §2002:14.7.1.2.2 /
§2014:14.8.1.2.2 (BY CONTENT or VALUE), §2002:14.8.35.2 SR21 / §2014:14.9.35.2 SR22 (the SET rule), §2002:8.4.2.12.3 GR1 and GR3 /
§2014:8.4.2.13.3 GR1 and GR3 (program-address-identifier), §2002:8.4.2.11.3 GR1 and GR2 / §2014:8.4.2.11.3 GR1 and GR2
(data-address-identifier); each was checked with `cite.py --check`. `tests/WiseOwl.Cobol.Tests.Unit/PointerArgumentCitationTests.cs`
pins both regimes at 2002, 2014 and 2023 on the refused CALL goldens. COBOL1688 and COBOL0828 stay in
`edition-citation-sweep.json`, because other sites of those codes still cite §2023 alone at 2002 and 2014.

**Sites:** `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/PtrBinder.cs` (`PtrBinder.AddressConformanceReason`,
`PtrBinder.ByReferenceRule`, `PtrBinder.SendingRule`).
