# The fourteen named diagnostics, probed at --std 2002 and --std 2014 (wave 20262453)

Method: every refusal golden of the code compiled at both editions (`run_probe.py --std 2002|2014`), the message's `§` citations read.

**Already cite their own edition at both editions (recorded, no change):** COBOL1628 (§2002:14.8.4.2 / §2014:14.9.4.2), COBOL1655 (§2002:13.16.43.2 SR4 / §2014:13.18.45.2 SR4),
COBOL1553 (§2002:14.1.2 / §2014:14.2.2), COBOL2749 (§2002:13.16.55.2 / §2014:13.18.57.2), COBOL0891 (§2002:12.2.6.2 / §2014:12.3.6.2), COBOL1914 (§2002:14.8.47.2 / §2014:14.9.47.2),
COBOL0859 (§2002:14.8.45.2 / §2014:14.9.45.2), COBOL0813 (§2002:13.16.58.1, 13.16.58.3 GR14 / §2014:13.18.60.1, 13.18.60.3 GR21; new 2002 witness pb5922-object-reference-unknown-class).

**Fixed here:** COBOL2143 at 2014 named `§2023:13.18.54.4 GR4`; the 2014 rule is `§2014:13.18.54.3 GR4` (cite.py OK), now chosen by `Edition.Cite`. COBOL1627 at 2002 had two rows with no refusal witness (LOG argument-1 class, LOCALE-TIME argument-1 class and length): three 2002 goldens, rows 2002-AR-15.43.2-1 and 2002-AR-15.42.2-1 CONFORMS.

**Left, with the mechanism named (a decision, not a deferral of the rule):**
- COBOL1560 and COBOL1707 (the screen module): `ScreenFacility` writes `§2023:` clause numbers into about ten messages and the descriptors' `Title` text carries them too; `DiagnosticDescriptor` has a per-edition title only for 1985 (`Title1985`). The 2002 licence is §2002:B.3 item 1 and the clause numbers differ per edition (SCREEN SECTION 13.8 / 13.9 / 13.9; SPECIAL-NAMES 12.2.6 / 12.3.6 / 12.3.7; DISPLAY 14.8.10 / 14.9.10 / 14.9.11; SET 14.8.35 / 14.9.35 / 14.9.39). The fix is a per-edition title on the descriptor plus an edition clause table in `ScreenFacility`, belonging with PB5581 (the 2002 licence and witnesses). Both stay in `edition-citation-sweep.json`.
- COBOL1688 (CALL argument conformance) and COBOL1627 (intrinsic argument rules): a `§2023:` or `§2014:` citation rides inside messages whose own rule is already the edition's (e.g. `§2023:14.9.25.3 SR1` of a MOVE rule, `§2014:8.5.1.9` at 2002). COBOL1688 stays in the ratchet; this is the PB6488 two-arm sweep.
- The EC-REPORT-INACTIVE run-time text: the runtime has no edition; it names §2023 only (ExceptionState.cs), so it is the same mechanism question as the other EC texts and stays with PB6488.
