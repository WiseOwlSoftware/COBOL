      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-3
      *> rules: [2014-SR-14.9.31.2-3]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.31.2 SR3 (RESUME statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNOK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
           RESUME AT M2.
       H2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "Y" TO R.
       M2.
           DISPLAY "M2"
           GOBACK.
       END FUNCTION FNOK.
       
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3FA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION FNOK TO X
           DISPLAY X
           STOP RUN.
