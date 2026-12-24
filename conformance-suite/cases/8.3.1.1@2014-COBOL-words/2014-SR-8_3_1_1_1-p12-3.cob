      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1_1-p12-3
      *> rules: [2014-SR-8.3.1.1.1-p12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.1 p12 (COBOL words). A refusal: the rule forbids
      *> line 43 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> OPEN names the file by its externalized name.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12CC AS "LITC" INHERITS FROM BASE.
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
       END CLASS S12CC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S12FC AS "LITFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION S12FC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12PC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12CC AS "LITC"
           FUNCTION S12FC AS "LITFN".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "extuse.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL AS "LITF".
       01 XR PIC X(3).
       PROCEDURE DIVISION.
       M-P.
           INVOKE S12CC "SAY"
           DISPLAY FUNCTION S12FC
           OPEN OUTPUT LITF
           CLOSE XF
           STOP RUN.
       END PROGRAM S12PC.
