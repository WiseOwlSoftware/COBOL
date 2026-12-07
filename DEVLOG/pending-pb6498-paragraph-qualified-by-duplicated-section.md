## A paragraph qualified by a duplicated section-name is the one paragraph of that name under any section of that name

**Re-probe (576df7fcf0, --std 85).** `PERFORM P2 OF S1` and `GO TO P2 OF S1` with two sections named S1 and P2 in only one were refused
COBOL2121, naming the qualifier S1 and telling the user to write the qualifier they had written.

**Fix.** `ProcedureNames.ProcedureNamed` no longer demands that the qualifier identify one section on its own: new
`QualifiedParagraph` collects the paragraphs of that name in every section of the qualifier's name (§1985:IV.4.3.8.1 SRL2.1 tests
the whole reference; §2023:8.4.2.2.3 SR1 words it the same). One is the paragraph; several in one section stay SR7's
`InSectionDuplicate`; several across sections are the new `ProcedureAmbiguityRule.QualifiedParagraph`, which
`StatementValidation.RejectAmbiguousProcedureName` reports as a nonunique paragraph reference (`P2 OF S1`) no qualifier separates.
The COBOL2121 catalog text and CONTROL_FLOW_DESIGN.md state the whole-reference reading.

**Sweep.** PERFORM, PERFORM THRU, GO TO, GO TO DEPENDING, ALTER, SORT INPUT/OUTPUT PROCEDURE (THRU) and USE FOR DEBUGGING ON all resolve
through this one function; each probed accepted at 85, PERFORM/SORT also at 2023 (same rule text, so the edition arms agree).

**Goldens.** `pb6498-perform-...-85`, `pb6498-goto-alter-...-85` (accepted, outputs computed from the rules) and
`pb6498-paragraph-in-both-duplicated-sections-85` (refused at 85/2002/2014/2023 with the new wording). Targeted tests: 6 of 6 pb6498
conformance rows Passed, 325 neighbouring conformance rows and 30 unit drift tests Passed.
