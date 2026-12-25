      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-8
      *> rules: [2002-SR-8.4.2.2.2-8, 2014-SR-8.4.2.2.2-10,
      *>    SR-8.4.3.2.3-10]
      *> requires: [A.3-15]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_2_2_2-8-control
      *>---
      *> §2002:8.4.2.2.2 SR8 (Function-identifier). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1554 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC S9(4) BINARY.
       01 R PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE N RETURNING R.
           COMPUTE R = N * 2.
       END FUNCTION TWICE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B PIC S9(4) BINARY VALUE 21.
       01 D PIC 9(4).
       PROCEDURE DIVISION.
<<         MOVE FUNCTION TWICE(A) TO D.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM MAINP.
