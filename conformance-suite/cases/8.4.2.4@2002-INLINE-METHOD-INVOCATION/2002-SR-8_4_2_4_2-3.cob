      *>--- conformance-case
      *> id: 2002-SR-8_4_2_4_2-3
      *> rules: [2002-SR-8.4.2.4.2-3, 2014-SR-8.4.2.4.2-3,
      *>    SR-8.4.3.4.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_2_4_2-3-control
      *>---
      *> §2002:8.4.2.4.2 SR3 (Inline method invocation). A refusal: the
      *> rule forbids line 33 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0825 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CNT.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           INVOKE CNT "NEW" RETURNING O
<<         MOVE O :: "NOPE" TO N
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
