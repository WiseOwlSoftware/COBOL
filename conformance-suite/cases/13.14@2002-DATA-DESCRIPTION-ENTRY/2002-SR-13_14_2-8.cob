      *>--- conformance-case
      *> id: 2002-SR-13_14_2-8
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_14_2-8-ok
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR8 (Data description entry). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0870 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X PIC S9(9) USAGE BINARY-LONG.
       PROCEDURE DIVISION.
           MOVE 5 TO X
           DISPLAY "OK"
           STOP RUN.
