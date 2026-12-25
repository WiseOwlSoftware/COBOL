      *>--- conformance-case
      *> id: 2002-SR-13_16_10_2-1
      *> rules: [2002-SR-13.16.10.2-1, 2014-SR-13.18.10.2-1,
      *>    2014-GR-13.18.10.3-2, 2002-GR-13.16.10.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.10.2 SR1 (BLOCK CONTAINS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program DISPLAYs WS-COUNT, an unedited numeric item (PIC 9),
      *> whose display form the portability rules forbid relying on.
      *> BLOCK CONTAINS 2 TO 5 meets SR1: integer-2 > integer-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BLKFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           BLOCK CONTAINS 2 TO 5 RECORDS.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-ED PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO F1-REC
           WRITE F1-REC
           MOVE "BRAVO" TO F1-REC
           WRITE F1-REC
           MOVE "DELTA" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
               READ F1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY F1-REC
               END-READ
           END-PERFORM
           CLOSE F1
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "COUNT " WS-COUNT-ED
           STOP RUN.
