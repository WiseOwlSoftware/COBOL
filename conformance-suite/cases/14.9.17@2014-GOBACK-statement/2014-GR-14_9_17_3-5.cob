      *>--- conformance-case
      *> id: 2014-GR-14_9_17_3-5
      *> rules: [2014-GR-14.9.17.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.17.3 GR5 (GOBACK statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR5OP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr5op.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-GOBACK.
       D-FLOW-P.
           DISPLAY "FLOW RAISED".
           STOP RUN.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           CALL "GR5SUB".
           DISPLAY "BACK-IN-DECL".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           STOP RUN.
       END PROGRAM GR5OP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR5SUB.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN-SUB".
           GOBACK.
       END PROGRAM GR5SUB.
