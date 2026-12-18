      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_3
      *> rules: [2002-GR-14.5.12.1.4-L2.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 GRL2.3 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       EXC-PARA.
           DISPLAY "PROPAGATED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           MOVE "NONE" TO WS-FLAG
           CALL "SUBPROG" USING WS-FLAG
           DISPLAY "FLAG " WS-FLAG
           STOP RUN.
       END PROGRAM MAINPROG.
       >>TURN EC-ALL CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9 VALUE 9.
       LINKAGE SECTION.
       01 LK-FLAG PIC X(6).
       PROCEDURE DIVISION USING LK-FLAG.
       SUB-PARA.
           MOVE "BEFORE" TO LK-FLAG
           ADD 1 TO WS-NUM
           MOVE "AFTER" TO LK-FLAG
           GOBACK.
       END PROGRAM SUBPROG.
