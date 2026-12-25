      *>--- conformance-case
      *> id: 2002-SR-8_4_5_5-p1
      *> rules: [2002-SR-8.4.5.5-p1, SR-8.4.6.6-p1, 2014-SR-8.4.5.5-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_5_5-p1-control
      *>---
      *> §2002:8.4.5.5 p1 (Scope of names). A refusal: the rule forbids
      *> line 18 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1501 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2.
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 9(4) VALUE 3.
       PROCEDURE DIVISION.
<<         MOVE FUNCTION DOUBLEIT(Y) TO X.
           IF X = 6 DISPLAY "OK" END-IF.
           STOP RUN.
       END PROGRAM MAINP.
