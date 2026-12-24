      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_26
      *> rules: [2002-GR-14.5.12.1.5-T14.26, 2014-GR-14.6.12.1.5-T14.36]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21, 2014-A.3-31, 2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 26 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-EOP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "EOPTEST.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 3 LINES WITH FOOTING AT 2.
       01  PRT-REC            PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-I               PIC 99 VALUE 0.
       01  WS-SEEN            PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
               MOVE "LINE" TO PRT-REC
               WRITE PRT-REC AFTER ADVANCING 1 LINE
                   AT END-OF-PAGE
                       IF WS-SEEN = 0
                           MOVE 1 TO WS-SEEN
                           DISPLAY "EOP SEEN"
                           DISPLAY FUNCTION EXCEPTION-STATUS
                       END-IF
               END-WRITE
           END-PERFORM
           CLOSE PRT-FILE
           DISPLAY "DONE"
           STOP RUN.
