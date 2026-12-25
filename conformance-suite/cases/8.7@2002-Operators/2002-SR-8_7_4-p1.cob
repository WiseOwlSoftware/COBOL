      *>--- conformance-case
      *> id: 2002-SR-8_7_4-p1
      *> rules: [2002-SR-8.7.4-p1, 2014-SR-8.7.4-p1, SR-8.7.4-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_7_4-p1-control
      *>---
      *> §2002:8.7.4 p1 (Operators). A refusal: the rule forbids line 24
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL2993 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(2).
       PROCEDURE DIVISION.
<<         MOVE C1:: "GETV" TO X
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM P1.
