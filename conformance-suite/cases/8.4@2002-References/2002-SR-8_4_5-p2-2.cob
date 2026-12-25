      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p2-2
      *> rules: [2002-SR-8.4.5-p2, 2014-SR-8.4.5-p2,
      *>    2002-SR-8.4.5.1-p2, 2014-SR-8.4.5.1-p2, SR-8.4.6.2.1-p2,
      *>    GR-8.6.7-2, 2014-GR-8.6.6-2, 2002-GR-8.6.6-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "the scope of
      *>    names makes INNERX a name with no declaration in OUTERP"}
      *> control: 2002-SR-8_4_5-p2-2-control
      *>---
      *> §2002:8.4.5 p2 (References). A refusal: the rule forbids line 5
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1639 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.6.7 GR2 (§2014:8.6.6 GR2, §2002:8.6.6 GR2): both
      *> programs may refer to global data "either in the containing
      *> program or in any program that directly or indirectly contains
      *> the containing program". INNERX is global in the contained
      *> program, so the containing one may not. Fails if a global
      *> name is made known outward too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "INNERP"
<<         DISPLAY INNERX
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INNERX GLOBAL PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY INNERX
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
