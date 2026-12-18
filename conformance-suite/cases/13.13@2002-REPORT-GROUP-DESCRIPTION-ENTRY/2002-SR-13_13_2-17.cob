      *>--- conformance-case
      *> id: 2002-SR-13_13_2-17
      *> rules: [2002-SR-13.13.2-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR17 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GIPRES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 9 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(3).
       01  WS-VAL PIC 9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) SOURCE WS-KEY GROUP INDICATE.
           05  COLUMN 5 PIC 9 SOURCE WS-VAL.
           05  COLUMN 7 PIC X(3) VALUE "BIG"
               PRESENT WHEN WS-VAL > 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "AAA" TO WS-KEY
           MOVE 7 TO WS-VAL
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "ACCEPTED " WS-KEY
           STOP RUN.
