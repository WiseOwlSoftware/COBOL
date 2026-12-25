      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_94
      *> rules: [2002-GR-14.5.12.1.5-T14.94, GR-14.6.13.1.1-p7]
      *> accept: [2002, 2023]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 94 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCRIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SCR-IMP SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-IMP.
       SCR-IMP-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "EC-SCREEN-IMP ACCEPTED"
           IF WS-FLAG = "N"
               DISPLAY "NO SCREEN EXCEPTION"
           END-IF
           STOP RUN.
