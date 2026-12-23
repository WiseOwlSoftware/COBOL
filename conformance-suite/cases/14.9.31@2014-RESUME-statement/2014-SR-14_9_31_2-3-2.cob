      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-3-2
      *> rules: [2014-SR-14.9.31.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.31.2 SR3 (RESUME statement). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0714 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNBAD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
           RESUME AT H2.
       H2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "Y" TO R.
       M2.
           DISPLAY "M2"
           GOBACK.
       END FUNCTION FNBAD.
       
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3FR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION FNBAD TO X
           DISPLAY X
           STOP RUN.
