      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-19
      *> rules: [2002-SR-14.8.22.2-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR19 (INVOKE statement). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1632 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE 42 TO RES
           EXIT METHOD.
       END METHOD GETVAL.
       END FACTORY.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE CNT "GETVAL" RETURNING FUNCTION NUMVAL("1")
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
