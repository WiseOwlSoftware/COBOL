      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_61-2
      *> rules: [2002-GR-14.5.12.1.5-T14.61, 2014-GR-14.6.12.1.5-T14.72,
      *>    GR-14.6.13.1.6-T13.97]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 61 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING OMITTED
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC X(3) VALUE SPACES.
       LINKAGE SECTION.
       01 LK-A PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL LK-A.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
           MOVE LK-A TO WS-B
           DISPLAY "NO EXCEPTION"
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
