## Entry 4815 — 2026-12-16 00:45 PST — WiseOwl's 2002 failures triaged: 14 down to 2, four compiler fixes and ten wrong expectations

The 2002 record held 14 tests WiseOwl fails. Each was judged against the 2002 text first.

Compiler fixes:
- **PICTURE ending in '.' with spaces before the separator period.** §2002:F.2 item 101: "one or more spaces may precede the
  following separator period" (§2002:13.16.38.2 SR8); 2014 and 2023 forbid it again ("without an intervening separator space").
  `01 E PIC ZZ9. .` was a syntax error at every edition. The lexer now reads the '.' into the character-string when only spaces
  stand before a separator period (`CobolLexerBase.OnPictureString` rule 4), and `PictureSeparatorPeriodRule` (COBOL2419) allows
  the spaces at 2002 only. Its message now cites each edition's own rule, and at 85 a trailing ',' cites GR4, not GR5.
- **Boolean COMPUTE of a lone ZERO at 2002.** §2002:14.8.7.3 GR3 moves the value by the MOVE rules, where 2014 and 2023 store it
  (PB6374's replication), so `COMPUTE B = B-NOT ZERO` gives 10000000 at 2002. New `DialectBehavior.BooleanComputeReplicatesPositionlessValue`
  (2014; VCR row 7.146).
- **An ON SIZE ERROR phrase sets the last exception status without a TURN.** "When the SIZE ERROR phrase is specified for an
  arithmetic statement, checking for the size error condition is enabled" (§2002:14.6.4; §2023:14.7.5), so `FUNCTION
  EXCEPTION-STATUS` inside the phrase names EC-SIZE-TRUNCATION at 2002 and 2023, as PB5751's addendum reads it. WiseOwl set it only
  under `>>TURN EC-SIZE`.
- **COBOL0902 for WITH DEBUGGING MODE's USE FOR DEBUGGING** reports at the USE statement, not the section header
  (`VersionConformancePass.VisitDeclarativeSection`, `VisitPositioned`).

Wrong expectations corrected (each against the 2002 text or a documented implementor choice):
- SQRT under ARITHMETIC IS STANDARD: the move to a resultant without ROUNDED rounds to 31 digits first (§2002:8.8.1.3.1.3 GR3):
  ...724210.
- INITIALIZE of a reference-modified PIC A item: the slice stays alphabetic at 2002 (§2002:8.4.2.3.3 GR6; 1985 has the same pair of
  rules, item L5.2 naming alphabetic outright). The 85|2002 variant R:1985-GR-IV.4.3.8.4.4-5, which compared 1985's category list
  with 2002's operation rule, is now not-variant (same-rule); its judgments, reach and judgment refutations go.
- SET of an index out of range with checking off: stored, per D-SET-INDEX-UNCHECKED (§2002:14.5.12.1.2).
- DISPLAY of a trailing-P item writes the P zeros, per DOC-A.1-56 (§2002:14.8.10.3 GR1).
- pb2740's two omitted-branch TURN tests: the phrase itself enables checking, so the status names EC-SIZE-TRUNCATION.
- pb157's NZ leg at 2002: the boolean COMPUTE moves its value, so `B-NOT ZERO` lands as 100000 (§2002:14.8.7.3 GR3, §2002:14.5.8 GR6).
- g85_f01_04 at 2002 (PB7245): after DE-B's NEXT GROUP 5 is saved, TERMINATE restores LINE-COUNTER, because the clause "will have
  no effect at all if a TERMINATE is next executed" (§2002:13.16.35.3 GR4a; VCR row 7.59). RA's last page footing reads LC 5 at 2002,
  10 at 1985. The register's judgment that 7.59 does not reach the test, and its refutation, are overturned.
- The three pb5803 `>>` pseudo-text tests withdrawn from 2002: a line-initial `>>` is a compiler directive there (§2002:7.2.2
  SR2, SR5), and directives are forbidden in pseudo-text (§2002:7.1.2.2 SR13, §2002:7.1.3.2 SR11).

Left: the two pb5577 VALIDATE tests (one declarative per
VALIDATE under USE GR11, mythos's fix in flight on validate-one-use). GnuCOBOL 2002 verdicts re-measured for the five tests whose
expectation changed; 85 and 2002 points re-recorded. New refusal twin `suite02-picture-period-space-separator-refused` (COBOL2419
at 85, 2014, 2023).
