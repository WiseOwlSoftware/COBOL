      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_95
      *> rules: [2002-GR-14.5.12.1.5-T14.95]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 95 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCRTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-NUM  PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SCR-TRUNC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-ITEM-TRUNCATED.
       SCR-TRUNC-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           ADD 5 TO WS-NUM
           DISPLAY "NUM=" WS-NUM
           DISPLAY "FLAG=" WS-FLAG
           STOP RUN.
