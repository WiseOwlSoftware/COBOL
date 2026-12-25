      *>--- conformance-case
      *> id: 2002-SR-12_2_2-1
      *> rules: [2002-SR-12.2.2-1, 2014-SR-12.3.2-1, SR-12.3.3-1,
      *>    1985-SR-VI.4.2-p3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-12_2_2-1-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.2 SR1 (Configuration section). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1643 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
<<     CONFIGURATION SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
