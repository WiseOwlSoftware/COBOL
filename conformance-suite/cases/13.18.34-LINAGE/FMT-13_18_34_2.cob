      *>--- conformance-case
      *> id: FMT-13_18_34_2
      *> rules: [FMT-13.18.34.2]
      *> accept: {from: 2023}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.34.2 (LINAGE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS 10 LINES WITH FOOTING AT 8
           LINES AT TOP 2 LINES AT BOTTOM 2.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LC  PIC 99.
       01  WS-I   PIC 99 VALUE 0.
       01  WS-EOP PIC 99 VALUE 0.
       01  WS-LC-E PIC Z9.
       01  WS-EOP-E PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           MOVE LINAGE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E
           PERFORM 7 TIMES
              ADD 1 TO WS-I
              MOVE "LINE" TO PRT-REC
              WRITE PRT-REC BEFORE ADVANCING 1 LINE
                 AT END-OF-PAGE MOVE WS-I TO WS-EOP
              END-WRITE
           END-PERFORM
           MOVE LINAGE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E
           MOVE WS-EOP TO WS-EOP-E
           DISPLAY "EOP " WS-EOP-E
           CLOSE PRT
           STOP RUN.
