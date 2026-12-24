      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1_1-p12-2
      *> rules: [2014-SR-8.3.1.1.1-p12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.1 p12 (COBOL words). A refusal: the rule forbids
      *> line 43 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1501 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A function-identifier names the function by its
      *> externalized name.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12CB AS "LITC" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "SAID".
       END METHOD SAY.
       END FACTORY.
       END CLASS S12CB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S12FB AS "LITFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION S12FB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12CB AS "LITC"
           FUNCTION S12FB AS "LITFN".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "extuse.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL AS "LITF".
       01 XR PIC X(3).
       PROCEDURE DIVISION.
       M-P.
           INVOKE S12CB "SAY"
           DISPLAY FUNCTION LITFN
           OPEN OUTPUT XF
           CLOSE XF
           STOP RUN.
       END PROGRAM S12PB.
