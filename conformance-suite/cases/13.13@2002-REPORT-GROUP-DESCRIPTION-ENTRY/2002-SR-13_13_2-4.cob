      *>--- conformance-case
      *> id: 2002-SR-13_13_2-4
      *> rules: [2002-SR-13.13.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR4 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: SR4: the first entry that follows a report
      *> description entry shall be a level 1 entry; the test DISPLAYs
      *> WS-PC PIC 9, an unedited numeric item, against suite
      *> portability rules; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLVL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-PC  PIC Z.
       REPORT SECTION.
       RD  R1.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DETAIL-LINE
           MOVE PAGE-COUNTER OF R1 TO WS-PC
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "PAGE-COUNTER " WS-PC
           DISPLAY "REPORT DONE"
           STOP RUN.
