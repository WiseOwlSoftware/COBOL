      *>--- conformance-case
      *> id: 2014-GR-14_9_13_3-2
      *> rules: [2014-GR-14.9.13.3-2, 2014-GR-14.6.2.1.1-p2,
      *>    2002-GR-14.8.13.3-2]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.3 GR2 (EXIT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G5715F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g5715f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-EC PIC X(19).
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-EXIT.
       D-FLOW-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "FLOW " WS-EC.
           STOP RUN.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           PERFORM D-GB-P.
           DISPLAY "BACK-IN-DECL".
       D-GB SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-G5715F.
       D-GB-P.
           DISPLAY "IN-GB-P".
           EXIT FUNCTION.
           DISPLAY "AFTER-EXIT".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE 3 TO RES.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           GOBACK.
       END FUNCTION G5715F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5715FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G5715F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01  W-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION G5715F TO W.
           MOVE W TO W-E
           DISPLAY "R=" W-E.
           STOP RUN.
       END PROGRAM G5715FM.
