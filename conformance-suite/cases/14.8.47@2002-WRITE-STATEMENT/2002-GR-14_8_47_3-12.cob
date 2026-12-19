      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-12
      *> rules: [2002-GR-14.8.47.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR12 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR12: if the number of bytes to be written is
      *> greater than the bytes in record-name-1, the content of the
      *> bytes that extend beyond the end of record-name-1 are
      *> undefined; what the text leaves to the implementor, which this
      *> test does not show: GR12 leaves the bytes after SHORT-REC's 10
      *> in the 20-byte record undefined, so no output can show this
      *> rule's effect. Only the first 10 bytes are defined. The test
      *> also DISPLAYs unedited numeric WS-CNT; the draft edits it
      *> (undefined: §2002:B.2 item 68); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRGR12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "WRGR12.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 20 CHARACTERS.
       01  SHORT-REC PIC X(10).
       01  LONG-REC  PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-ED PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO SHORT-REC
           WRITE SHORT-REC
           MOVE "KLMNOPQRSTUVWXYZ0123" TO LONG-REC
           WRITE LONG-REC
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
              READ F1
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END
                    ADD 1 TO WS-CNT
                    DISPLAY LONG-REC(1:10)
              END-READ
           END-PERFORM
           CLOSE F1
           MOVE WS-CNT TO WS-CNT-ED
           DISPLAY WS-CNT-ED
           STOP RUN.
