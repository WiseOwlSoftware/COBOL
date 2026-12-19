      *>--- conformance-case
      *> id: 2002-GR-9_1_1-1
      *> rules: [2002-GR-9.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 GR1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Suite rule:
      *> never DISPLAY an unedited numeric item. DISPLAY "COUNT " WS-CNT
      *> shows PIC 9 WS-CNT directly; it must be MOVEd to a
      *> numeric-edited item first; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKTST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "BLKFIL2"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F BLOCK CONTAINS 3 RECORDS.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ONE" TO F-REC
           WRITE F-REC
           MOVE "TWO" TO F-REC
           WRITE F-REC
           MOVE "FOUR" TO F-REC
           WRITE F-REC
           MOVE "FIVE" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       DISPLAY F-REC
               END-READ
           END-PERFORM
           CLOSE F
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           STOP RUN.
