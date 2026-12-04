## PB6712: three 1985 messages cite the 1985 rule, and the run time's messages are counted

Re-probe on this build (`run_probe.py --std 85`): all three reproduced. COBOL2318 for a switch's mnemonic-name used as a condition ended in
`ISO §2023:8.8.4.6.1; the §2023:8.8.4.6.2 format` inside its `what` words; COBOL1639 for `MOVE A TO ADDRESS OF A` said "§2023:8.9 does not
reserve the word"; the run-time `CALL "NOSUCH"` ended `(ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)`.

The first two pass `EditionCitationNet` because each line also cites a §1985 rule, so the net (which asks for "a later edition and no 1985
rule") was blind to an arm that names only 2023 beside one that cites 1985. I measured the strict form (any later-edition citation at 85 outside
an edition gate): 221 refusals, 528 lines, 415 of them COBOL0903's obsolete-element notes, the rest quoting 2023 on purpose for a function or a
construct 1985 lacks. So the strict form is not a net; the mixed arm is found by reading, and each arm this note closed is pinned by its own
refusal at 85.

Fixes, at the one place each belongs: `ConditionBinder` (the switch arm cites §1985:VI.6.3.1.4, and its alphabet-name sibling the class-condition
format §1985:VI.6.3.1.2), `UnreservedKeywordReference.Report` and its sibling `OoBinder.UnreservedPredefinedObjectRefusal` (§1985:IV.8, the list of
reserved words), and the run time's program-not-found message: the run time has no edition, so `CallEmitter.NotFoundRuleText` hands the call
site's `EditionInfo.CiteRule` to `ProgramTable.CallProgram` as `notFoundRule` (§1985:X.5.2.4 GR3 at 85, nothing emitted where the run time's own
rule stands, so emitted code at 2002 and later is unchanged).

The run-time half of the net: `RuntimeMessageEditionRatchetDriftTests` counts the runtime source lines whose string literal names a §2023
clause, per file (297 lines in 66 files, re-measured after main's PB6606 split of ActivationRelations), as a ratchet that only shrinks. Goldens: refusals `pb6712-switch-mnemonic-as-condition` (all editions,
COBOL2318) and `pb6712-address-unreserved-receiver` (85, COBOL1639); `RunTimeMessageEditionCitationTests` runs the CALL at 85 and 2023.
`pb1673-null-undeclared-at-85` follows the new words. PB6712 stays `half`: the 297 lines are the remaining sweep.

Targeted tests: Conformance `WiseOwlRefusal*`, `EditionCitationNet*`, `RunTimeMessageEditionCitation*`, `RunTimeLocateFault*` Passed 12759 of 12759;
RepoDrift `RuntimeMessageEditionRatchet*` Passed 7 of 7.
