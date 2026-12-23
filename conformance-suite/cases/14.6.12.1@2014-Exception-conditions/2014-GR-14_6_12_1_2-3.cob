      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_2-3
      *> rules: [2014-GR-14.6.12.1.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.2 GR3 (Exception conditions). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.6.12.1.2-3: EC-FLOW-GLOBAL-EXIT is not
      *> propagated under PROPAGATE ON
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-EXIT.
       D1.
           DISPLAY "WRONG PROPAGATED".
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "MAIN START"
           CALL "PGSUB"
           DISPLAY "WRONG BACK"
           STOP RUN.
       END PROGRAM PGMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PGSUB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "IN GLOBAL DECL"
           PERFORM D2-P.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D2-P.
           DISPLAY "LEAVING"
           EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "WRONG NOT REACHED"
           GOBACK.
       END PROGRAM PGSUB.
