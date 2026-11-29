## The STRING, UNSTRING and VALIDATE class-closed positions become OperandPositions rows; VALIDATE refuses a deferred operand (PB6384, PB6397, PB6395)

Wave 20262194 group B, three R2 findings of the PB1754 review with one root, the statement binders' private operand
screens.

**PB6384, the register.** The four integer positions of STRING and UNSTRING (STRING WITH POINTER identifier-4,
§2023:14.9.43.3 SR7; UNSTRING WITH POINTER identifier-7, §2023:14.9.48.3 SR6; COUNT IN identifier-6 and TALLYING IN
identifier-8, SR5) were asked by `StringUnstringBinder.StrUnstrIsInteger`, a private predicate fixed twice in that copy
alone (PB543, PB5734), and VALIDATE identifier-1's class closure (§2023:14.9.50.3 SR2) was a hand test in
`ValidateBinder.ScreenValidateOperand`, restated in `Expand`. `OperandClasses` gains `UnscaledIntegerItem`,
`MessageTagItem`, `ObjectItem`, `PointerItem` and `OtherClassItem`, so `OperandClassScreen.ClassesOf` gives every Table 2
class a member and a closure written as exclusions is a row. Five rows join `OperandPositions` (`StringPointer`,
`UnstringPointer`, `UnstringCountIn`, `UnstringTallying`, each COBOL1651 with its 1985 rule; `ValidateIdentifier`,
COBOL4778); each position makes one `Screen` call and the private tests are deleted. The self-review found the screen's
reference-modified description citing 2023's rule ("alphanumeric or national") at `--std 85`; it now cites
§1985:IV.4.3.8.4.4 GR5 there. VALIDATE's elements (GR2) and SEND's
integer operands (`CommunicationBinder.IsIntegerItem`) ask the new `OperandClassScreen.IsIn`. Codes are unchanged; the
messages take the register's wording. `OperandClassScreenDriftTests` holds 11 rows against nine shapes (a trailing-P
integer and a pointer added; the pointer selects SET Format 7 and is held to "refused"). Three inventory rows
(SR-13.18.60.3-10, SR-14.9.43.3-7, SR-14.9.48.3-5) were re-anchored by a record_verdicts batch (3 rows, 3 witnesses
retired, GAP 1 -> 1).

**PB6397.** `ValidateBinder.Expand` and STRING's SR5 INTO screen ask `ItemCategory.IsEditedCategory`.

**PB6395.** Re-probed: `VALIDATE A LINAGE-COUNTER` compiled with only the COBOL1756 "aborts the run unit" warning and ran
`DONE`, skipping the register. `ScreenValidateOperand` now refuses a deferred special register under SR1 (COBOL4777) and
reports any other deferred shape through `PlaceOrReported` (COBOL0899), so no member of the implicit series (GR3) is
dropped. Witness `pb6395-validate-special-register-operand` (refuse-at 2002, 2014, 2023). The sweep found no other
implicit-series binder that drops a deferred operand.

Targeted tests: Unit `FullyQualifiedName~DriftTests` and the door tests, 30620 passed; RepoDrift
`SpecTraceabilityInventory`, 22 passed; Conformance (VALIDATE, STRING, UNSTRING, SEND and refmod cases and their screen
tests), 1618 passed, the new golden's three refusals among them. The neutrality oracle (`compare_oracle.py` against the base
ee11a40ed040): every differing case is a reworded diagnostic with the same code at the same position, plus the three
added pb6395 cases; no emitted C# differs.
